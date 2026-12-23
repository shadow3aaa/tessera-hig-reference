import Foundation
import SwiftUI

public struct SystemSettingsScreen: View {
    @State private var airplaneMode = false
    @State private var wifiEnabled = true
    @State private var automaticAppearance = true
    @State private var trueTone = true
    @State private var selectedAppearance = "Automatic"
    @State private var textScale = 0.5
    @State private var steppedColumns = 3.0
    @State private var retryCount = 3
    @State private var accentColor = Color.cyan
    @State private var scheduledDate = Date(timeIntervalSince1970: 1_798_012_860)
    @State private var advancedExpanded = true

    private let appearances = ["Light", "Dark", "Automatic"]

    public init() {}

    public var body: some View {
        Form {
            Section {
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 52, height: 52)
                        Text("TS")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tessera Studio")
                            .font(.headline)
                        Text("Apple Account, iCloud+, Media & Developer Settings")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 4)
                .higProbe("settings_profile_header", kind: "ProfileRow", label: "Tessera Studio")
            }

            Section("Connectivity") {
                Toggle(isOn: $airplaneMode) {
                    settingsBadgeLabel("Airplane Mode", symbol: "airplane", color: .orange)
                }
                .higProbe("toggle_airplane_mode", kind: "Toggle", label: "Airplane Mode")

                Toggle(isOn: $wifiEnabled) {
                    settingsBadgeLabel("Wi-Fi", symbol: "wifi", color: .blue)
                }
                .higProbe("toggle_wifi", kind: "Toggle", label: "Wi-Fi")

                LabeledContent {
                    Text("Studio-5G")
                        .foregroundStyle(.secondary)
                } label: {
                    settingsBadgeLabel("Current Network", symbol: "network", color: .teal)
                }
                .higProbe("labeled_network", kind: "LabeledContent", label: "Current Network")
            }

            Section("Display & Appearance") {
                Picker(selection: $selectedAppearance) {
                    ForEach(appearances, id: \.self) { item in
                        Text(item).tag(item)
                    }
                } label: {
                    settingsBadgeLabel("Theme Mode", symbol: "circle.lefthalf.filled", color: .indigo)
                }
                .pickerStyle(.segmented)
                .higProbe("picker_theme_segmented", kind: "SegmentedPicker", label: "Theme Mode")

                Toggle(isOn: $trueTone) {
                    settingsBadgeLabel("True Tone Optics", symbol: "sun.max.fill", color: .yellow)
                }
                .higProbe("toggle_true_tone", kind: "Toggle", label: "True Tone Optics")

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Display Brightness")
                            .font(.subheadline)
                        Spacer()
                        Text("\(Int(textScale * 100))%")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $textScale, in: 0...1) {
                        Text("Brightness")
                    } minimumValueLabel: {
                        Image(systemName: "sun.min")
                            .foregroundStyle(.secondary)
                    } maximumValueLabel: {
                        Image(systemName: "sun.max.fill")
                            .foregroundStyle(.secondary)
                    }
                }
                .higProbe("slider_brightness", kind: "Slider", label: "Display Brightness")

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Snapped Grid Columns")
                            .font(.subheadline)
                        Spacer()
                        Text("\(Int(steppedColumns)) cols")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $steppedColumns, in: 1...6, step: 1)
                }
                .higProbe("slider_stepped_columns", kind: "SteppedSlider", label: "Snapped Grid Columns")
            }

            Section("Schedule & Personalization") {
                Stepper(value: $retryCount, in: 1...10) {
                    HStack {
                        settingsBadgeLabel("Frame Retry Budget", symbol: "arrow.clockwise", color: .green)
                        Spacer()
                        Text("\(retryCount)×")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
                .higProbe("stepper_retry_budget", kind: "Stepper", label: "Frame Retry Budget")

                DatePicker(
                    "Quiet Hours Start",
                    selection: $scheduledDate,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .datePickerStyle(.compact)
                .higProbe("datepicker_quiet_hours", kind: "DatePicker", label: "Quiet Hours Start")

                ColorPicker("Highlight Tint", selection: $accentColor)
                    .higProbe("colorpicker_tint", kind: "ColorPicker", label: "Highlight Tint")

                DisclosureGroup("Advanced Rendering Diagnostics", isExpanded: $advancedExpanded) {
                    LabeledContent("GPU Pipeline", value: "Metal / WebGPU")
                    LabeledContent("Stencil Nesting Limit", value: "255")
                    Link(
                        "Apple Human Interface Guidelines",
                        destination: URL(string: "https://developer.apple.com/design/human-interface-guidelines")!
                    )
                    .higProbe("link_apple_hig", kind: "Link", label: "Apple Human Interface Guidelines")
                }
                .higProbe("disclosure_diagnostics", kind: "DisclosureGroup", label: "Advanced Rendering Diagnostics")
            }
        }
        .formStyle(.grouped)
        .higProbe("system_settings_form", kind: "GroupedForm")
    }

    private func settingsBadgeLabel(_ title: String, symbol: String, color: Color) -> some View {
        Label {
            Text(title)
        } icon: {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(color, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }
}
