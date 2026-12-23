import Foundation
import SwiftUI

public let higRootCoordinateSpace = "hig_root"

public struct HigRect: Codable, Equatable, Sendable {
    public var x: Double
    public var y: Double
    public var width: Double
    public var height: Double

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.x = (x * 100.0).rounded() / 100.0
        self.y = (y * 100.0).rounded() / 100.0
        self.width = (width * 100.0).rounded() / 100.0
        self.height = (height * 100.0).rounded() / 100.0
    }

    public init(_ rect: CGRect) {
        self.init(
            x: Double(rect.origin.x),
            y: Double(rect.origin.y),
            width: Double(rect.size.width),
            height: Double(rect.size.height)
        )
    }
}

public struct HigEdgeInsetsData: Codable, Equatable, Sendable {
    public var top: Double
    public var leading: Double
    public var bottom: Double
    public var trailing: Double

    public init(top: Double = 0, leading: Double = 0, bottom: Double = 0, trailing: Double = 0) {
        self.top = (top * 100.0).rounded() / 100.0
        self.leading = (leading * 100.0).rounded() / 100.0
        self.bottom = (bottom * 100.0).rounded() / 100.0
        self.trailing = (trailing * 100.0).rounded() / 100.0
    }
}

public struct HigMeasuredElement: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var kind: String
    public var label: String?
    public var frame: HigRect

    public init(id: String, kind: String, label: String? = nil, frame: HigRect) {
        self.id = id
        self.kind = kind
        self.label = label
        self.frame = frame
    }
}

public struct HigScreenCaptureManifest: Codable, Sendable {
    public var platform: String
    public var osVersion: String
    public var deviceName: String
    public var screenId: String
    public var screenTitle: String
    public var appearance: String
    public var viewportPoints: HigRect
    public var scaleFactor: Double
    public var safeAreaInsets: HigEdgeInsetsData
    public var elements: [HigMeasuredElement]

    public init(
        platform: String,
        osVersion: String,
        deviceName: String,
        screenId: String,
        screenTitle: String,
        appearance: String,
        viewportPoints: HigRect,
        scaleFactor: Double,
        safeAreaInsets: HigEdgeInsetsData,
        elements: [HigMeasuredElement]
    ) {
        self.platform = platform
        self.osVersion = osVersion
        self.deviceName = deviceName
        self.screenId = screenId
        self.screenTitle = screenTitle
        self.appearance = appearance
        self.viewportPoints = viewportPoints
        self.scaleFactor = scaleFactor
        self.safeAreaInsets = safeAreaInsets
        self.elements = elements.sorted { lhs, rhs in
            if lhs.frame.y != rhs.frame.y {
                return lhs.frame.y < rhs.frame.y
            }
            if lhs.frame.x != rhs.frame.x {
                return lhs.frame.x < rhs.frame.x
            }
            return lhs.id < rhs.id
        }
    }
}

public struct HigMeasurementsPreferenceKey: PreferenceKey {
    public static var defaultValue: [String: HigMeasuredElement] = [:]

    public static func reduce(
        value: inout [String: HigMeasuredElement],
        nextValue: () -> [String: HigMeasuredElement]
    ) {
        for (key, item) in nextValue() {
            value[key] = item
        }
    }
}

private struct HigProbeModifier: ViewModifier {
    let id: String
    let kind: String
    let label: String?

    func body(content: Content) -> some View {
        content.background(
            GeometryReader { proxy in
                let frame = proxy.frame(in: .named(higRootCoordinateSpace))
                Color.clear.preference(
                    key: HigMeasurementsPreferenceKey.self,
                    value: [
                        id: HigMeasuredElement(
                            id: id,
                            kind: kind,
                            label: label,
                            frame: HigRect(frame)
                        )
                    ]
                )
            }
        )
    }
}

extension View {
    public func higProbe(_ id: String, kind: String, label: String? = nil) -> some View {
        modifier(HigProbeModifier(id: id, kind: kind, label: label))
    }
}
