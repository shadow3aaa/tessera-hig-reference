import CoreGraphics
import Foundation
import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

public struct ResolvedColorValue: Codable, Sendable {
    public var r: Double
    public var g: Double
    public var b: Double
    public var a: Double
    public var hex: String

    public init(r: Double, g: Double, b: Double, a: Double) {
        let clamp = { (v: Double) in min(max(v, 0.0), 1.0) }
        let cr = clamp(r)
        let cg = clamp(g)
        let cb = clamp(b)
        let ca = clamp(a)
        self.r = (cr * 10000.0).rounded() / 10000.0
        self.g = (cg * 10000.0).rounded() / 10000.0
        self.b = (cb * 10000.0).rounded() / 10000.0
        self.a = (ca * 10000.0).rounded() / 10000.0
        let ri = Int((cr * 255.0).rounded())
        let gi = Int((cg * 255.0).rounded())
        let bi = Int((cb * 255.0).rounded())
        let ai = Int((ca * 255.0).rounded())
        self.hex = String(format: "#%02X%02X%02X%02X", ri, gi, bi, ai)
    }
}

public struct SemanticColorToken: Codable, Sendable {
    public var name: String
    public var light: ResolvedColorValue
    public var dark: ResolvedColorValue
}

public struct TypographyMetricToken: Codable, Sendable {
    public var style: String
    public var fontName: String
    public var pointSize: Double
    public var lineHeight: Double
    public var ascender: Double
    public var descender: Double
    public var leading: Double
    public var capHeight: Double
    public var xHeight: Double
}

public struct PlatformDesignTokens: Codable, Sendable {
    public var platform: String
    public var osVersion: String
    public var colors: [SemanticColorToken]
    public var typography: [TypographyMetricToken]
}

public enum DesignTokensDumper {
    private static func round2(_ value: CGFloat) -> Double {
        (Double(value) * 100.0).rounded() / 100.0
    }

    public static func dumpCurrentPlatform() -> PlatformDesignTokens {
        let osVersion = ProcessInfo.processInfo.operatingSystemVersionString
        #if canImport(UIKit) && !os(macOS)
        return dumpUIKit(osVersion: osVersion)
        #elseif canImport(AppKit)
        return dumpAppKit(osVersion: osVersion)
        #else
        return PlatformDesignTokens(
            platform: "unknown",
            osVersion: osVersion,
            colors: [],
            typography: []
        )
        #endif
    }

    #if canImport(UIKit) && !os(macOS)
    private static func resolveUIColor(_ color: UIColor, style: UIUserInterfaceStyle) -> ResolvedColorValue {
        let traits = UITraitCollection(userInterfaceStyle: style)
        let resolved = color.resolvedColor(with: traits)
        let srgbSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        if let converted = resolved.cgColor.converted(to: srgbSpace, intent: .defaultIntent, options: nil),
           let comps = converted.components, comps.count >= 4 {
            return ResolvedColorValue(
                r: Double(comps[0]),
                g: Double(comps[1]),
                b: Double(comps[2]),
                a: Double(comps[3])
            )
        }
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        return ResolvedColorValue(r: Double(r), g: Double(g), b: Double(b), a: Double(a))
    }

    private static func dumpUIKit(osVersion: String) -> PlatformDesignTokens {
        let namedColors: [(String, UIColor)] = [
            ("label", .label),
            ("secondaryLabel", .secondaryLabel),
            ("tertiaryLabel", .tertiaryLabel),
            ("quaternaryLabel", .quaternaryLabel),
            ("placeholderText", .placeholderText),
            ("separator", .separator),
            ("opaqueSeparator", .opaqueSeparator),
            ("link", .link),
            ("systemBackground", .systemBackground),
            ("secondarySystemBackground", .secondarySystemBackground),
            ("tertiarySystemBackground", .tertiarySystemBackground),
            ("systemGroupedBackground", .systemGroupedBackground),
            ("secondarySystemGroupedBackground", .secondarySystemGroupedBackground),
            ("tertiarySystemGroupedBackground", .tertiarySystemGroupedBackground),
            ("systemFill", .systemFill),
            ("secondarySystemFill", .secondarySystemFill),
            ("tertiarySystemFill", .tertiarySystemFill),
            ("quaternarySystemFill", .quaternarySystemFill),
            ("tintColor", .tintColor),
            ("systemBlue", .systemBlue),
            ("systemGreen", .systemGreen),
            ("systemIndigo", .systemIndigo),
            ("systemOrange", .systemOrange),
            ("systemPink", .systemPink),
            ("systemPurple", .systemPurple),
            ("systemRed", .systemRed),
            ("systemTeal", .systemTeal),
            ("systemYellow", .systemYellow),
            ("systemGray", .systemGray),
            ("systemGray2", .systemGray2),
            ("systemGray3", .systemGray3),
            ("systemGray4", .systemGray4),
            ("systemGray5", .systemGray5),
            ("systemGray6", .systemGray6),
        ]

        let colors = namedColors.map { name, color in
            SemanticColorToken(
                name: name,
                light: resolveUIColor(color, style: .light),
                dark: resolveUIColor(color, style: .dark)
            )
        }

        let standardTraits = UITraitCollection(preferredContentSizeCategory: .large)
        let textStyles: [(String, UIFont.TextStyle)] = [
            ("largeTitle", .largeTitle),
            ("title1", .title1),
            ("title2", .title2),
            ("title3", .title3),
            ("headline", .headline),
            ("subheadline", .subheadline),
            ("body", .body),
            ("callout", .callout),
            ("footnote", .footnote),
            ("caption1", .caption1),
            ("caption2", .caption2),
        ]

        let typography = textStyles.map { name, style in
            let font = UIFont.preferredFont(forTextStyle: style, compatibleWith: standardTraits)
            return TypographyMetricToken(
                style: name,
                fontName: font.fontName,
                pointSize: round2(font.pointSize),
                lineHeight: round2(font.lineHeight),
                ascender: round2(font.ascender),
                descender: round2(font.descender),
                leading: round2(font.leading),
                capHeight: round2(font.capHeight),
                xHeight: round2(font.xHeight)
            )
        }

        return PlatformDesignTokens(
            platform: "iOS",
            osVersion: osVersion,
            colors: colors,
            typography: typography
        )
    }
    #endif

    #if canImport(AppKit)
    private static func resolveNSColor(_ color: NSColor, appearanceName: NSAppearance.Name) -> ResolvedColorValue {
        var result = ResolvedColorValue(r: 0, g: 0, b: 0, a: 1)
        if let appearance = NSAppearance(named: appearanceName) {
            appearance.performAsCurrentDrawingAppearance {
                if let srgb = color.usingColorSpace(.sRGB) {
                    result = ResolvedColorValue(
                        r: Double(srgb.redComponent),
                        g: Double(srgb.greenComponent),
                        b: Double(srgb.blueComponent),
                        a: Double(srgb.alphaComponent)
                    )
                }
            }
        }
        return result
    }

    private static func dumpAppKit(osVersion: String) -> PlatformDesignTokens {
        let namedColors: [(String, NSColor)] = [
            ("labelColor", .labelColor),
            ("secondaryLabelColor", .secondaryLabelColor),
            ("tertiaryLabelColor", .tertiaryLabelColor),
            ("quaternaryLabelColor", .quaternaryLabelColor),
            ("placeholderTextColor", .placeholderTextColor),
            ("separatorColor", .separatorColor),
            ("linkColor", .linkColor),
            ("windowBackgroundColor", .windowBackgroundColor),
            ("underPageBackgroundColor", .underPageBackgroundColor),
            ("controlBackgroundColor", .controlBackgroundColor),
            ("controlColor", .controlColor),
            ("controlTextColor", .controlTextColor),
            ("disabledControlTextColor", .disabledControlTextColor),
            ("selectedContentBackgroundColor", .selectedContentBackgroundColor),
            ("unemphasizedSelectedContentBackgroundColor", .unemphasizedSelectedContentBackgroundColor),
            ("controlAccentColor", .controlAccentColor),
            ("keyboardFocusIndicatorColor", .keyboardFocusIndicatorColor),
            ("systemBlue", .systemBlue),
            ("systemGreen", .systemGreen),
            ("systemIndigo", .systemIndigo),
            ("systemOrange", .systemOrange),
            ("systemPink", .systemPink),
            ("systemPurple", .systemPurple),
            ("systemRed", .systemRed),
            ("systemTeal", .systemTeal),
            ("systemYellow", .systemYellow),
            ("systemGray", .systemGray),
        ]

        let colors = namedColors.map { name, color in
            SemanticColorToken(
                name: name,
                light: resolveNSColor(color, appearanceName: .aqua),
                dark: resolveNSColor(color, appearanceName: .darkAqua)
            )
        }

        let textStyles: [(String, NSFont.TextStyle)] = [
            ("largeTitle", .largeTitle),
            ("title1", .title1),
            ("title2", .title2),
            ("title3", .title3),
            ("headline", .headline),
            ("subheadline", .subheadline),
            ("body", .body),
            ("callout", .callout),
            ("footnote", .footnote),
            ("caption1", .caption1),
            ("caption2", .caption2),
        ]

        let typography = textStyles.map { name, style in
            let font = NSFont.preferredFont(forTextStyle: style)
            let lineHeight = font.ascender - font.descender + font.leading
            return TypographyMetricToken(
                style: name,
                fontName: font.fontName,
                pointSize: round2(font.pointSize),
                lineHeight: round2(lineHeight),
                ascender: round2(font.ascender),
                descender: round2(font.descender),
                leading: round2(font.leading),
                capHeight: round2(font.capHeight),
                xHeight: round2(font.xHeight)
            )
        }

        return PlatformDesignTokens(
            platform: "macOS",
            osVersion: osVersion,
            colors: colors,
            typography: typography
        )
    }
    #endif
}
