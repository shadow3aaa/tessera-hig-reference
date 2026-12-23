import SwiftUI

public struct IndicatorsAndEmptyScreen: View {
    @State private var shaderCompileProgress = 0.68
    @State private var frameBudgetUsage = 0.34
    @State private var memoryHeadroom = 0.62
    @State private var batteryLevel = 0.86

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                progressCard
                gaugesCard
                emptyStateCard
            }
            .padding(20)
        }
        .higProbe("indicators_scroll", kind: "ScrollView")
    }

    private var progressCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                ProgressView(value: shaderCompileProgress, total: 1.0) {
                    HStack {
                        Text("Precompiling Metal & WebGPU Pipelines")
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text("68%")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                } currentValueLabel: {
                    Text("28 of 42 pipeline states warm")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .progressViewStyle(.linear)
                .higProbe("progress_linear_pipelines", kind: "ProgressView", label: "Precompiling Pipelines")

                ProgressView(value: 0.45, total: 1.0) {
                    Text("Asset Bundle Verification")
                        .font(.subheadline)
                }
                .tint(.teal)
                .higProbe("progress_linear_tinted", kind: "ProgressView", label: "Asset Bundle Verification")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Determinate Progress Views", systemImage: "chart.bar.doc.horizontal.fill")
        }
        .higProbe("box_progress_views", kind: "GroupBox", label: "Determinate Progress Views")
    }

    private var gaugesCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 18) {
                Gauge(value: frameBudgetUsage, in: 0...1) {
                    Text("120 Hz Frame Budget (2.8 ms / 8.33 ms)")
                        .font(.subheadline.weight(.medium))
                } currentValueLabel: {
                    Text("34%")
                        .monospacedDigit()
                } minimumValueLabel: {
                    Text("0 ms")
                        .font(.caption)
                } maximumValueLabel: {
                    Text("8.3 ms")
                        .font(.caption)
                }
                .gaugeStyle(.linearCapacity)
                .tint(Gradient(colors: [.green, .mint, .cyan]))
                .higProbe("gauge_linear_capacity", kind: "Gauge", label: "Frame Budget")

                HStack(spacing: 24) {
                    VStack(spacing: 6) {
                        Gauge(value: frameBudgetUsage) {
                            Text("GPU")
                        } currentValueLabel: {
                            Text("34%")
                        }
                        .gaugeStyle(.accessoryCircular)
                        .tint(.cyan)
                        .higProbe("gauge_circular_gpu", kind: "CircularGauge", label: "GPU")

                        Text("GPU Load")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 6) {
                        Gauge(value: memoryHeadroom) {
                            Text("VRAM")
                        } currentValueLabel: {
                            Text("62%")
                        }
                        .gaugeStyle(.accessoryCircularCapacity)
                        .tint(.indigo)
                        .higProbe("gauge_circular_vram", kind: "CircularCapacityGauge", label: "VRAM")

                        Text("Atlas Cache")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Thermal Headroom")
                            .font(.caption.weight(.medium))
                        Gauge(value: batteryLevel) {
                            Text("Nominal")
                        }
                        .gaugeStyle(.accessoryLinearCapacity)
                        .tint(.green)
                        .higProbe("gauge_accessory_linear", kind: "AccessoryLinearGauge", label: "Thermal Headroom")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Capacity & Accessory Gauges", systemImage: "gauge.with.needle.fill")
        }
        .higProbe("box_gauges", kind: "GroupBox", label: "Capacity & Accessory Gauges")
    }

    private var emptyStateCard: some View {
        GroupBox {
            ContentUnavailableView {
                Label("No Recorded Trace Snapshots", systemImage: "waveform.path.ecg.rectangle")
            } description: {
                Text("Capture a GPU frame trace or import a reference bundle to compare layout geometry and pixels.")
            } actions: {
                HStack(spacing: 12) {
                    Button("Start Capture") {}
                        .buttonStyle(.borderedProminent)
                    Button("Import Bundle…") {}
                        .buttonStyle(.bordered)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 220)
            .higProbe("content_unavailable_traces", kind: "ContentUnavailableView", label: "No Recorded Trace Snapshots")
        } label: {
            Label("Content Unavailable View", systemImage: "tray")
        }
        .higProbe("box_empty_state", kind: "GroupBox", label: "Content Unavailable View")
    }
}
