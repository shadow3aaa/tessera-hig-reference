import Combine
import Foundation
import HigShowcase
import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

private struct AutomationRequest: Codable {
    var seq: Int
    var screen: String
    var appearance: String
}

@MainActor
final class AppCaptureCoordinator: ObservableObject {
    @Published var selectedScreen: ShowcaseScreen = .liquidGlass
    @Published var forcedColorScheme: ColorScheme? = nil
    var latestElements: [HigMeasuredElement] = []

    private var lastHandledSeq: Int = -1
    private var isAutomationEnabled: Bool {
        ProcessInfo.processInfo.environment["HIG_AUTOMATION"] == "1"
    }

    func startIfNeeded() {
        guard isAutomationEnabled else { return }
        #if canImport(UIKit)
        UIView.setAnimationsEnabled(false)
        #endif
        Task { @MainActor in
            await runAutomationLoop()
        }
    }

    private func ipcDirectory() throws -> URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("hig_ipc", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private func runAutomationLoop() async {
        do {
            let dir = try ipcDirectory()
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

            // Dump runtime platform design tokens immediately on startup
            let tokens = DesignTokensDumper.dumpCurrentPlatform()
            try encoder.encode(tokens).write(to: dir.appendingPathComponent("design_tokens.json"))

            // Apply current window interface style and signal boot readiness
            applyUIKitWindowStyle(scheme: .light)
            try? await Task.sleep(nanoseconds: 350_000_000)
            try Data("ok\n".utf8).write(to: dir.appendingPathComponent("booted.ok"), options: .atomic)

            let requestURL = dir.appendingPathComponent("request.json")
            let decoder = JSONDecoder()

            while !Task.isCancelled {
                if let data = try? Data(contentsOf: requestURL),
                   let req = try? decoder.decode(AutomationRequest.self, from: data),
                   req.seq != lastHandledSeq {
                    lastHandledSeq = req.seq
                    await handleRequest(req, in: dir, encoder: encoder)
                }
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
        } catch {
            fputs("[TesseraHigApp] Automation error: \(error)\n", stderr)
        }
    }

    private func handleRequest(_ req: AutomationRequest, in dir: URL, encoder: JSONEncoder) async {
        let targetScreen = ShowcaseScreen(rawValue: req.screen) ?? .liquidGlass
        let isDark = (req.appearance.lowercased() == "dark")
        let scheme: ColorScheme = isDark ? .dark : .light

        #if canImport(UIKit)
        UIView.setAnimationsEnabled(false)
        #endif

        forcedColorScheme = scheme
        selectedScreen = targetScreen
        applyUIKitWindowStyle(scheme: scheme)

        // Allow SwiftUI NavigationStack/TabView/SplitView + GeometryReader preferences + CoreAnimation to settle
        try? await Task.sleep(nanoseconds: 550_000_000)

        let manifest = buildManifest(screen: targetScreen, appearance: isDark ? "dark" : "light")
        let layoutURL = dir.appendingPathComponent("layout_\(req.seq).json")
        if let jsonData = try? encoder.encode(manifest) {
            try? jsonData.write(to: layoutURL, options: .atomic)
        }

        let ackURL = dir.appendingPathComponent("ack_\(req.seq).txt")
        try? Data("\(req.seq)\n".utf8).write(to: ackURL, options: .atomic)
    }

    private func applyUIKitWindowStyle(scheme: ColorScheme) {
        #if canImport(UIKit)
        let style: UIUserInterfaceStyle = (scheme == .dark) ? .dark : .light
        for scene in UIApplication.shared.connectedScenes {
            if let windowScene = scene as? UIWindowScene {
                for window in windowScene.windows {
                    window.overrideUserInterfaceStyle = style
                    window.setNeedsLayout()
                    window.layoutIfNeeded()
                }
            }
        }
        #endif
    }

    private func buildManifest(screen: ShowcaseScreen, appearance: String) -> HigScreenCaptureManifest {
        let osVersion = ProcessInfo.processInfo.operatingSystemVersionString
        #if canImport(UIKit)
        var viewport = CGRect(x: 0, y: 0, width: 393, height: 852)
        var scale: Double = 3.0
        var insets = HigEdgeInsetsData()
        let deviceName = UIDevice.current.name
        let idiom = UIDevice.current.userInterfaceIdiom == .pad ? "iPadOS" : "iOS"

        for scene in UIApplication.shared.connectedScenes {
            if let windowScene = scene as? UIWindowScene,
               let window = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first {
                viewport = window.bounds
                scale = Double(windowScene.screen.scale)
                let uiInsets = window.safeAreaInsets
                insets = HigEdgeInsetsData(
                    top: Double(uiInsets.top),
                    leading: Double(uiInsets.left),
                    bottom: Double(uiInsets.bottom),
                    trailing: Double(uiInsets.right)
                )
                break
            }
        }

        return HigScreenCaptureManifest(
            platform: idiom,
            osVersion: osVersion,
            deviceName: deviceName,
            screenId: screen.rawValue,
            screenTitle: screen.title,
            appearance: appearance,
            viewportPoints: HigRect(viewport),
            scaleFactor: scale,
            safeAreaInsets: insets,
            elements: latestElements
        )
        #else
        return HigScreenCaptureManifest(
            platform: "macOS",
            osVersion: osVersion,
            deviceName: "Mac",
            screenId: screen.rawValue,
            screenTitle: screen.title,
            appearance: appearance,
            viewportPoints: HigRect(x: 0, y: 0, width: 1120, height: 760),
            scaleFactor: 2.0,
            safeAreaInsets: HigEdgeInsetsData(),
            elements: latestElements
        )
        #endif
    }
}

@main
struct TesseraHigApp: App {
    @StateObject private var coordinator = AppCaptureCoordinator()

    var body: some Scene {
        WindowGroup {
            ShowcaseRootView(
                selectedScreen: $coordinator.selectedScreen,
                onMeasurementsUpdate: { elements in
                    coordinator.latestElements = elements
                }
            )
            .preferredColorScheme(coordinator.forcedColorScheme)
            .onAppear {
                coordinator.startIfNeeded()
            }
        }
        #if os(macOS)
        .defaultSize(width: 1120, height: 760)
        #endif
    }
}
