import SwiftUI

public struct PresentationsScreen: View {
    @State private var showSheet = false
    @State private var showPopover = false
    @State private var showAlert = false
    @State private var showConfirmation = false
    @State private var showInspector = false
    @State private var suppressFutureAlerts = false

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                interactiveTriggersBox
                sheetCompositionPreviewBox
                alertCompositionPreviewBox
            }
            .padding(20)
        }
        .inspector(isPresented: $showInspector) {
            Form {
                Section("Layer Properties") {
                    LabeledContent("Material", value: "Liquid Glass")
                    LabeledContent("Corner Style", value: "Continuous 24pt")
                    LabeledContent("Blend Group", value: "Primary Toolbar")
                }
            }
            .inspectorColumnWidth(min: 240, ideal: 260, max: 300)
        }
        .sheet(isPresented: $showSheet) {
            NavigationStack {
                Form {
                    Section("Export Configuration") {
                        LabeledContent("Target Scale", value: "@2x & @3x Retina")
                        LabeledContent("Color Profile", value: "sRGB IEC61966-2.1")
                    }
                }
                .navigationTitle("Export Reference")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Export") { showSheet = false }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .alert("Reset Reference Baselines?", isPresented: $showAlert) {
            Button("Reset Baselines", role: .destructive) {}
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All cached golden screenshots in the local workspace will be regenerated on the next capture run.")
        }
        .confirmationDialog(
            "Export Snapshot Archive",
            isPresented: $showConfirmation,
            titleVisibility: .visible
        ) {
            Button("Export Lossless PNG + JSON") {}
            Button("Export Layout Manifest Only") {}
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Choose an output format for the selected HIG reference screen.")
        }
        .higProbe("presentations_scroll", kind: "ScrollView")
    }

    private var interactiveTriggersBox: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 14) {
                Text("Trigger native modal sheets, popovers, alerts, confirmation dialogs, and trailing inspectors.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        presentationButtons
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Button("Present Sheet") { showSheet = true }
                                .buttonStyle(.borderedProminent)
                            Button("Show Popover") { showPopover = true }
                                .buttonStyle(.bordered)
                        }
                        HStack(spacing: 10) {
                            Button("Critical Alert") { showAlert = true }
                                .buttonStyle(.bordered)
                            Button("Action Sheet") { showConfirmation = true }
                                .buttonStyle(.bordered)
                            Button("Toggle Inspector") { showInspector.toggle() }
                                .buttonStyle(.bordered)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Interactive Presentation Triggers", systemImage: "macwindow.on.rectangle")
        }
        .higProbe("box_presentation_triggers", kind: "GroupBox", label: "Interactive Presentation Triggers")
    }

    @ViewBuilder
    private var presentationButtons: some View {
        Button("Present Sheet") { showSheet = true }
            .buttonStyle(.borderedProminent)
            .higProbe("btn_trigger_sheet", kind: "Button", label: "Present Sheet")

        Button("Show Popover") { showPopover = true }
            .buttonStyle(.bordered)
            .popover(isPresented: $showPopover) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Inspector Popover")
                        .font(.headline)
                    Text("Anchored non-modal callout surface with automatic arrow placement.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
                .frame(width: 240)
            }
            .higProbe("btn_trigger_popover", kind: "Button", label: "Show Popover")

        Button("Critical Alert") { showAlert = true }
            .buttonStyle(.bordered)
            .higProbe("btn_trigger_alert", kind: "Button", label: "Critical Alert")

        Button("Confirmation") { showConfirmation = true }
            .buttonStyle(.bordered)
            .higProbe("btn_trigger_confirmation", kind: "Button", label: "Confirmation")

        Button("Inspector") { showInspector.toggle() }
            .buttonStyle(.bordered)
            .higProbe("btn_trigger_inspector", kind: "Button", label: "Inspector")
    }

    private var sheetCompositionPreviewBox: some View {
        GroupBox {
            VStack(spacing: 0) {
                Capsule()
                    .fill(.tertiary)
                    .frame(width: 36, height: 5)
                    .padding(.top, 10)

                HStack {
                    Button("Cancel") {}
                        .buttonStyle(.glass)
                    Spacer()
                    Text("New Capture Profile")
                        .font(.headline)
                    Spacer()
                    Button("Done") {}
                        .buttonStyle(.glassProminent)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                Divider()

                VStack(alignment: .leading, spacing: 10) {
                    LabeledContent("Target Device", value: "iPhone 18 Pro · macOS 27")
                    LabeledContent("Scale Factor", value: "2.0× / 3.0× Retina")
                    LabeledContent("Backdrop Sampling", value: "PaddedLocal (24 pt)")
                }
                .font(.subheadline)
                .padding(16)
            }
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(.quaternary, lineWidth: 1)
            )
            .padding(.top, 6)
            .higProbe("sheet_anatomy_specimen", kind: "SheetSpecimen", label: "New Capture Profile")
        } label: {
            Label("Sheet Chrome & Detent Handle Specimen", systemImage: "rectangle.bottomhalf.inset.filled")
        }
        .higProbe("box_sheet_specimen", kind: "GroupBox", label: "Sheet Chrome & Detent Handle Specimen")
    }

    private var alertCompositionPreviewBox: some View {
        GroupBox {
            HStack {
                Spacer(minLength: 0)
                VStack(spacing: 14) {
                    ZStack(alignment: .bottomTrailing) {
                        Image(systemName: "trash.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(.red)
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                            .padding(3)
                            .background(.black.opacity(0.75), in: .circle)
                    }

                    VStack(spacing: 6) {
                        Text("Delete Cached Golden Captures?")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                        Text("Removing this snapshot set cannot be undone. Future runs will re-render every screen from scratch.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    Toggle("Do not ask again for draft branches", isOn: $suppressFutureAlerts)
                        .font(.footnote)

                    HStack(spacing: 10) {
                        Button("Cancel") {}
                            .buttonStyle(.bordered)
                            .frame(maxWidth: .infinity)
                        Button("Delete", role: .destructive) {}
                            .buttonStyle(.borderedProminent)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(20)
                .frame(maxWidth: 340)
                .background(.thickMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(.quaternary, lineWidth: 1)
                )
                .higProbe("alert_anatomy_specimen", kind: "AlertSpecimen", label: "Delete Cached Golden Captures?")
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8)
        } label: {
            Label("Critical Alert & Suppression Specimen", systemImage: "exclamationmark.bubble.fill")
        }
        .higProbe("box_alert_specimen", kind: "GroupBox", label: "Critical Alert & Suppression Specimen")
    }
}
