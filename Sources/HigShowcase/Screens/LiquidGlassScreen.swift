import SwiftUI

public struct LiquidGlassScreen: View {
    @State private var selectedMode = "Explore"
    @State private var playbackActive = true
    @State private var volume = 0.72

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                heroGlassStage
                buttonAndTintShowcase
                fusedGlassToolbarCard
            }
            .padding(20)
        }
        .higProbe("liquid_glass_scroll", kind: "ScrollView")
    }

    private var heroGlassStage: some View {
        ZStack(alignment: .bottom) {
            ZStack {
                MeshGradient(
                    width: 3,
                    height: 3,
                    points: [
                        [0.0, 0.0], [0.5, 0.0], [1.0, 0.0],
                        [0.0, 0.5], [0.58, 0.42], [1.0, 0.5],
                        [0.0, 1.0], [0.5, 1.0], [1.0, 1.0],
                    ],
                    colors: [
                        .indigo, .cyan, .mint,
                        .purple, .blue, .teal,
                        .pink, .orange, .yellow,
                    ]
                )

                // High-contrast geometric shapes behind the glass surfaces so refraction and lensing are crisp
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("SPATIAL AUDIO & OPTICS")
                                .font(.caption.weight(.semibold))
                                .tracking(1.1)
                                .foregroundStyle(.white.opacity(0.85))
                            Text(" Monterey Coastline ")
                                .font(.title.bold())
                                .foregroundStyle(.white)
                        }
                        Spacer()
                        Image(systemName: "waveform.badge.magnifyingglass")
                            .font(.system(size: 30, weight: .medium))
                            .foregroundStyle(.white.opacity(0.92))
                    }

                    HStack(spacing: 12) {
                        backdropMetricTile(title: "Refraction", value: "1.48 nD", symbol: "circle.hexagongrid.fill")
                        backdropMetricTile(title: "Elevation", value: "24 pt", symbol: "square.3.layers.3d.top.filled")
                        backdropMetricTile(title: "Luminance", value: "HDR", symbol: "sun.max.trianglebadge.exclamationmark.fill")
                    }
                    Spacer(minLength: 68)
                }
                .padding(22)
            }
            .frame(minHeight: 300)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

            // Floating Liquid Glass controls over rich colorful backdrop
            GlassEffectContainer(spacing: 20) {
                HStack(spacing: 12) {
                    Button {
                        playbackActive.toggle()
                    } label: {
                        Label(playbackActive ? "Playing" : "Paused", systemImage: playbackActive ? "pause.fill" : "play.fill")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.interactive(), in: .capsule)
                    .higProbe("glass_pill_play", kind: "LiquidGlassPill", label: "Playing")

                    HStack(spacing: 8) {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.subheadline)
                        Text("Spatial 72%")
                            .font(.subheadline.weight(.medium))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .glassEffect(.regular.tint(.cyan).interactive(), in: .capsule)
                    .higProbe("glass_pill_tinted", kind: "LiquidGlassPill", label: "Spatial 72%")

                    Spacer(minLength: 0)

                    Image(systemName: "airplayaudio")
                        .font(.subheadline.weight(.semibold))
                        .frame(width: 40, height: 40)
                        .glassEffect(.clear.interactive(), in: .circle)
                        .higProbe("glass_circle_clear", kind: "LiquidGlassCircle", label: "AirPlay")
                }
            }
            .padding(16)
            .higProbe("hero_glass_container", kind: "GlassEffectContainer")
        }
        .higProbe("hero_glass_stage", kind: "HeroCard")
    }

    private func backdropMetricTile(title: String, value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(.white)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(.white)
            Text(title)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.black.opacity(0.20), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var buttonAndTintShowcase: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.28),
                    Color.purple.opacity(0.26),
                    Color.orange.opacity(0.24),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Native Glass Button Styles")
                            .font(.headline)
                        Text("Standard .glass and .glassProminent styles over chromatic surfaces")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }

                HStack(spacing: 12) {
                    Button("Download") {}
                        .buttonStyle(.glassProminent)
                        .higProbe("btn_glass_prominent", kind: "Button", label: "Download")

                    Button("Preview") {}
                        .buttonStyle(.glass)
                        .higProbe("btn_glass_regular", kind: "Button", label: "Preview")

                    Button {
                    } label: {
                        Label("Bookmark", systemImage: "bookmark")
                    }
                    .buttonStyle(.glass)
                    .higProbe("btn_glass_icon", kind: "Button", label: "Bookmark")

                    Spacer(minLength: 0)
                }

                Slider(value: $volume, in: 0...1) {
                    Text("Ambient Intensity")
                } minimumValueLabel: {
                    Image(systemName: "sun.min")
                } maximumValueLabel: {
                    Image(systemName: "sun.max.fill")
                }
                .higProbe("glass_card_slider", kind: "Slider")
            }
            .padding(20)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .higProbe("glass_buttons_card", kind: "Card")
    }

    private var fusedGlassToolbarCard: some View {
        ZStack {
            LinearGradient(
                colors: [Color.teal.opacity(0.35), Color.indigo.opacity(0.35)],
                startPoint: .leading,
                endPoint: .trailing
            )

            VStack(alignment: .leading, spacing: 14) {
                Text("Fused GlassEffectContainer Cluster")
                    .font(.headline)
                Text("Adjacent glass shapes within the container spacing threshold merge smoothly at rest.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 24) {
                    // Merged cluster: container spacing (36) > HStack spacing (8)
                    GlassEffectContainer(spacing: 36) {
                        HStack(spacing: 8) {
                            ForEach(["pencil.tip", "lasso", "paintbrush.pointed.fill"], id: \.self) { symbol in
                                Image(systemName: symbol)
                                    .font(.headline)
                                    .frame(width: 44, height: 44)
                                    .glassEffect(.regular.interactive(), in: .circle)
                            }
                        }
                    }
                    .higProbe("fused_glass_cluster", kind: "GlassEffectContainer", label: "MergedTools")

                    // Distinct cluster: container spacing (12) < HStack spacing (16)
                    GlassEffectContainer(spacing: 12) {
                        HStack(spacing: 16) {
                            ForEach(["square.and.arrow.up", "ellipsis"], id: \.self) { symbol in
                                Image(systemName: symbol)
                                    .font(.headline)
                                    .frame(width: 44, height: 44)
                                    .glassEffect(.regular.interactive(), in: .circle)
                            }
                        }
                    }
                    .higProbe("separate_glass_cluster", kind: "GlassEffectContainer", label: "SeparateActions")

                    Spacer(minLength: 0)
                }
            }
            .padding(20)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .higProbe("fused_glass_card", kind: "Card")
    }
}
