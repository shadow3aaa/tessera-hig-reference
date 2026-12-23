#if os(macOS)
import AppKit
import Foundation
import HigShowcase
import SwiftUI

@MainActor
final class MacMeasurementCollector {
    var latest: [HigMeasuredElement] = []
}

@MainActor
private struct MacCaptureHostView: View {
    let screen: ShowcaseScreen
    let colorScheme: ColorScheme
    let collector: MacMeasurementCollector

    var body: some View {
        ShowcaseRootView(
            selectedScreen: .constant(screen),
            onMeasurementsUpdate: { elements in
                collector.latest = elements
            }
        )
        .environment(\.colorScheme, colorScheme)
        .preferredColorScheme(colorScheme)
    }
}

@MainActor
private func runMacCaptures(outputDirectory: URL) throws {
    let fm = FileManager.default
    try fm.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    // 1. Export macOS 27 runtime semantic color & typography tokens
    let tokens = DesignTokensDumper.dumpCurrentPlatform()
    let tokensData = try encoder.encode(tokens)
    try tokensData.write(to: outputDirectory.appendingPathComponent("design_tokens.json"))

    let viewportSize = NSSize(width: 1120, height: 760)
    let scale = 2.0
    let osVersion = ProcessInfo.processInfo.operatingSystemVersionString

    let appearances: [(String, NSAppearance.Name, ColorScheme)] = [
        ("light", .aqua, .light),
        ("dark", .darkAqua, .dark),
    ]

    for screen in ShowcaseScreen.allCases {
        for (appearanceLabel, appearanceName, scheme) in appearances {
            let collector = MacMeasurementCollector()
            let appearance = NSAppearance(named: appearanceName)

            let window = NSWindow(
                contentRect: NSRect(origin: .zero, size: viewportSize),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered,
                defer: false
            )
            window.isReleasedWhenClosed = false
            window.appearance = appearance
            window.title = "Tessera HIG Reference — \(screen.title)"

            let hostingView = NSHostingView(
                rootView: MacCaptureHostView(
                    screen: screen,
                    colorScheme: scheme,
                    collector: collector
                )
            )
            hostingView.appearance = appearance
            hostingView.frame = NSRect(origin: .zero, size: viewportSize)
            window.contentView = hostingView
            window.setContentSize(viewportSize)

            // Order window softly into WindowServer backing store so NSHostingView & Table/Form/TextEditor lay out completely
            window.orderBack(nil)

            for _ in 0..<8 {
                hostingView.needsLayout = true
                hostingView.layoutSubtreeIfNeeded()
                window.displayIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.06))
            }

            let bounds = hostingView.bounds
            let pixelsWide = Int((bounds.width * scale).rounded())
            let pixelsHigh = Int((bounds.height * scale).rounded())

            guard let rep = NSBitmapImageRep(
                bitmapDataPlanes: nil,
                pixelsWide: pixelsWide,
                pixelsHigh: pixelsHigh,
                bitsPerSample: 8,
                samplesPerPixel: 4,
                hasAlpha: true,
                isPlanar: false,
                colorSpaceName: .deviceRGB,
                bytesPerRow: 0,
                bitsPerPixel: 0
            ) else {
                throw NSError(domain: "HigMacCapture", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to allocate NSBitmapImageRep"])
            }
            rep.size = bounds.size

            appearance?.performAsCurrentDrawingAppearance {
                hostingView.cacheDisplay(in: bounds, to: rep)
            }

            guard let pngData = rep.representation(using: .png, properties: [:]) else {
                throw NSError(domain: "HigMacCapture", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
            }

            let baseName = "\(screen.rawValue)_\(appearanceLabel)"
            let pngURL = outputDirectory.appendingPathComponent("\(baseName).png")
            try pngData.write(to: pngURL)

            let manifest = HigScreenCaptureManifest(
                platform: "macOS",
                osVersion: osVersion,
                deviceName: "macOS Desktop Window (1120×760 @2x)",
                screenId: screen.rawValue,
                screenTitle: screen.title,
                appearance: appearanceLabel,
                viewportPoints: HigRect(bounds),
                scaleFactor: scale,
                safeAreaInsets: HigEdgeInsetsData(),
                elements: collector.latest
            )
            let manifestURL = outputDirectory.appendingPathComponent("\(baseName).json")
            try encoder.encode(manifest).write(to: manifestURL)

            print("[HigMacCapture] Captured \(baseName).png (\(pixelsWide)x\(pixelsHigh) px, \(collector.latest.count) elements)")
            window.orderOut(nil)
            window.close()
        }
    }
}

@MainActor
private func mainEntry() {
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    app.finishLaunching()

    var outputPath = "captures_out/macos-27"
    let args = CommandLine.arguments
    if let idx = args.firstIndex(of: "--output"), idx + 1 < args.count {
        outputPath = args[idx + 1]
    }
    let outputURL = URL(fileURLWithPath: outputPath)

    do {
        try runMacCaptures(outputDirectory: outputURL)
        print("[HigMacCapture] Completed all macOS captures -> \(outputURL.path)")
        exit(0)
    } catch {
        fputs("[HigMacCapture] ERROR: \(error)\n", stderr)
        exit(1)
    }
}

MainActor.assumeIsolated {
    mainEntry()
}
#else
@main
struct UnsupportedPlatformStub {
    static func main() {
        print("HigMacCapture is only supported on macOS.")
    }
}
#endif
