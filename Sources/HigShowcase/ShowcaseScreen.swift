import Foundation
import SwiftUI

public enum ShowcaseScreen: String, CaseIterable, Identifiable, Codable, Sendable {
    case liquidGlass = "01_liquid_glass"
    case systemSettings = "02_system_settings"
    case controlsAndMenus = "03_controls_and_menus"
    case searchAndInputs = "04_search_and_inputs"
    case collections = "05_collections"
    case indicatorsAndEmpty = "06_indicators_and_empty"
    case presentations = "07_presentations"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .liquidGlass:
            return "Liquid Glass"
        case .systemSettings:
            return "System Settings"
        case .controlsAndMenus:
            return "Controls & Menus"
        case .searchAndInputs:
            return "Search & Inputs"
        case .collections:
            return "Collections & Tables"
        case .indicatorsAndEmpty:
            return "Progress & Gauges"
        case .presentations:
            return "Sheets & Alerts"
        }
    }

    public var subtitle: String {
        switch self {
        case .liquidGlass:
            return "Lensing, GlassEffectContainer, floating bars & glass button styles"
        case .systemSettings:
            return "Grouped Settings form with toggles, pickers, sliders & steppers"
        case .controlsAndMenus:
            return "Button hierarchy, roles, control sizes, menus & choice controls"
        case .searchAndInputs:
            return "Searchable scopes, text fields, secure inputs & multiline editors"
        case .collections:
            return "Grouped lists, expandable outlines & multi-column data tables"
        case .indicatorsAndEmpty:
            return "Progress indicators, capacity gauges, group boxes & empty states"
        case .presentations:
            return "Modal sheets, inspector panels, popovers & critical alerts"
        }
    }

    public var systemImage: String {
        switch self {
        case .liquidGlass:
            return "sparkles.rectangle.stack.fill"
        case .systemSettings:
            return "gearshape.fill"
        case .controlsAndMenus:
            return "slider.horizontal.below.square.filled.and.square"
        case .searchAndInputs:
            return "magnifyingglass.circle.fill"
        case .collections:
            return "sidebar.squares.left"
        case .indicatorsAndEmpty:
            return "gauge.with.dots.needle.67percent"
        case .presentations:
            return "rectangle.portrait.on.rectangle.portrait.angled.fill"
        }
    }

    public var accentTint: Color {
        switch self {
        case .liquidGlass:
            return .cyan
        case .systemSettings:
            return .blue
        case .controlsAndMenus:
            return .indigo
        case .searchAndInputs:
            return .purple
        case .collections:
            return .teal
        case .indicatorsAndEmpty:
            return .orange
        case .presentations:
            return .pink
        }
    }
}

public struct ShowcaseRootView: View {
    @Binding public var selectedScreen: ShowcaseScreen
    public var onMeasurementsUpdate: (([HigMeasuredElement]) -> Void)?

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    public init(
        selectedScreen: Binding<ShowcaseScreen>,
        onMeasurementsUpdate: (([HigMeasuredElement]) -> Void)? = nil
    ) {
        self._selectedScreen = selectedScreen
        self.onMeasurementsUpdate = onMeasurementsUpdate
    }

    public var body: some View {
        Group {
            #if os(macOS)
            splitShell
            #else
            if horizontalSizeClass == .compact {
                compactTabShell
            } else {
                splitShell
            }
            #endif
        }
        .coordinateSpace(name: higRootCoordinateSpace)
        .onPreferenceChange(HigMeasurementsPreferenceKey.self) { dict in
            onMeasurementsUpdate?(Array(dict.values))
        }
    }

    private var splitShell: some View {
        NavigationSplitView(columnVisibility: .constant(.all)) {
            List(selection: Binding<ShowcaseScreen?>(
                get: { selectedScreen },
                set: { if let next = $0 { selectedScreen = next } }
            )) {
                Section("Apple HIG 27 Reference") {
                    ForEach(ShowcaseScreen.allCases) { screen in
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(screen.title)
                                    .font(.body)
                                Text(screen.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        } icon: {
                            Image(systemName: screen.systemImage)
                                .foregroundStyle(screen.accentTint)
                        }
                        .tag(screen)
                        .higProbe("sidebar_row_\(screen.rawValue)", kind: "SidebarRow", label: screen.title)
                    }
                }
            }
            .navigationTitle("Tessera HIG")
            #if os(macOS)
            .navigationSplitViewColumnWidth(min: 230, ideal: 250, max: 280)
            #endif
            .higProbe("navigation_sidebar", kind: "Sidebar")
        } detail: {
            NavigationStack {
                ShowcaseScreenDetailView(screen: selectedScreen)
            }
            .higProbe("navigation_detail", kind: "DetailColumn", label: selectedScreen.title)
        }
        .navigationSplitViewStyle(.balanced)
    }

    #if !os(macOS)
    private enum CompactTab: Hashable {
        case glass
        case settings
        case controls
        case inputs
        case catalog
    }

    private var compactTabBinding: Binding<CompactTab> {
        Binding<CompactTab>(
            get: {
                switch selectedScreen {
                case .liquidGlass: return .glass
                case .systemSettings: return .settings
                case .controlsAndMenus: return .controls
                case .searchAndInputs: return .inputs
                case .collections, .indicatorsAndEmpty, .presentations: return .catalog
                }
            },
            set: { tab in
                switch tab {
                case .glass: selectedScreen = .liquidGlass
                case .settings: selectedScreen = .systemSettings
                case .controls: selectedScreen = .controlsAndMenus
                case .inputs: selectedScreen = .searchAndInputs
                case .catalog:
                    switch selectedScreen {
                    case .collections, .indicatorsAndEmpty, .presentations:
                        break
                    default:
                        selectedScreen = .collections
                    }
                }
            }
        )
    }

    private var compactCatalogScreen: ShowcaseScreen {
        switch selectedScreen {
        case .collections, .indicatorsAndEmpty, .presentations:
            return selectedScreen
        default:
            return .collections
        }
    }

    private var compactTabShell: some View {
        TabView(selection: compactTabBinding) {
            Tab("Glass", systemImage: ShowcaseScreen.liquidGlass.systemImage, value: CompactTab.glass) {
                NavigationStack {
                    ShowcaseScreenDetailView(screen: .liquidGlass)
                }
            }
            Tab("Settings", systemImage: ShowcaseScreen.systemSettings.systemImage, value: CompactTab.settings) {
                NavigationStack {
                    ShowcaseScreenDetailView(screen: .systemSettings)
                }
            }
            Tab("Controls", systemImage: ShowcaseScreen.controlsAndMenus.systemImage, value: CompactTab.controls) {
                NavigationStack {
                    ShowcaseScreenDetailView(screen: .controlsAndMenus)
                }
            }
            Tab("Inputs", systemImage: ShowcaseScreen.searchAndInputs.systemImage, value: CompactTab.inputs) {
                NavigationStack {
                    ShowcaseScreenDetailView(screen: .searchAndInputs)
                }
            }
            Tab("Catalog", systemImage: "square.grid.2x2.fill", value: CompactTab.catalog) {
                NavigationStack {
                    ShowcaseScreenDetailView(screen: compactCatalogScreen)
                }
            }
        }
    }
    #endif
}

public struct ShowcaseScreenDetailView: View {
    public let screen: ShowcaseScreen

    public init(screen: ShowcaseScreen) {
        self.screen = screen
    }

    public var body: some View {
        Group {
            switch screen {
            case .liquidGlass:
                LiquidGlassScreen()
            case .systemSettings:
                SystemSettingsScreen()
            case .controlsAndMenus:
                ControlsAndMenusScreen()
            case .searchAndInputs:
                SearchAndInputsScreen()
            case .collections:
                CollectionsScreen()
            case .indicatorsAndEmpty:
                IndicatorsAndEmptyScreen()
            case .presentations:
                PresentationsScreen()
            }
        }
        .navigationTitle(screen.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.large)
        #endif
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                } label: {
                    Label("Filter", systemImage: "line.3.horizontal.decrease")
                }
                .higProbe("toolbar_filter_button", kind: "ToolbarButton", label: "Filter")

                Button {
                } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
                .higProbe("toolbar_share_button", kind: "ToolbarButton", label: "Share")
            }
        }
    }
}
