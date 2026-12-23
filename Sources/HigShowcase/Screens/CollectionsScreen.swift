import SwiftUI

private struct FileTreeNode: Identifiable {
    let id: String
    let name: String
    let symbol: String
    let tint: Color
    let sizeText: String
    var children: [FileTreeNode]? = nil
}

private struct PipelineBenchmarkRow: Identifiable {
    let id: String
    let pipeline: String
    let category: String
    let frameTimeMs: Double
    let status: String
}

public struct CollectionsScreen: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedRowId: PipelineBenchmarkRow.ID? = "glass"
    @State private var sortOrder = [KeyPathComparator(\PipelineBenchmarkRow.frameTimeMs)]
    @State private var cratesExpanded = true

    private let treeNodes: [FileTreeNode] = [
        FileTreeNode(
            id: "crates",
            name: "crates/tessera-components",
            symbol: "folder.fill",
            tint: .blue,
            sizeText: "42 files",
            children: [
                FileTreeNode(id: "glass", name: "glass.rs", symbol: "sparkles", tint: .cyan, sizeText: "19.8 KB"),
                FileTreeNode(id: "button", name: "button.rs", symbol: "capsule.fill", tint: .indigo, sizeText: "14.2 KB"),
                FileTreeNode(id: "table", name: "table.rs", symbol: "tablecells.fill", tint: .teal, sizeText: "18.6 KB"),
            ]
        ),
        FileTreeNode(
            id: "shaders",
            name: "pipelines/liquid_glass.wgsl",
            symbol: "function",
            tint: .purple,
            sizeText: "11.4 KB"
        ),
    ]

    @State private var rows: [PipelineBenchmarkRow] = [
        PipelineBenchmarkRow(id: "glass", pipeline: "Liquid Glass Lens", category: "Barrier Shader", frameTimeMs: 0.42, status: "Optimal"),
        PipelineBenchmarkRow(id: "text", pipeline: "Parley Text Atlas", category: "Raster Cache", frameTimeMs: 0.19, status: "Optimal"),
        PipelineBenchmarkRow(id: "shadow", pipeline: "Dual-Layer Shadow", category: "SDF Draw", frameTimeMs: 0.14, status: "Optimal"),
        PipelineBenchmarkRow(id: "clip", pipeline: "Stencil Shape Mask", category: "Depth/Stencil", frameTimeMs: 0.08, status: "Cached"),
    ]

    public init() {}

    public var body: some View {
        #if os(macOS)
        regularCollectionsLayout
        #else
        if horizontalSizeClass == .compact {
            compactCollectionsLayout
        } else {
            regularCollectionsLayout
        }
        #endif
    }

    private var regularCollectionsLayout: some View {
        VStack(alignment: .leading, spacing: 16) {
            GroupBox {
                Table(rows, selection: $selectedRowId, sortOrder: $sortOrder) {
                    TableColumn("Pipeline", value: \.pipeline) { row in
                        Text(row.pipeline)
                            .fontWeight(.medium)
                    }
                    TableColumn("Subsystem", value: \.category)
                    TableColumn("GPU Time", value: \.frameTimeMs) { row in
                        Text(String(format: "%.2f ms", row.frameTimeMs))
                            .monospacedDigit()
                    }
                    TableColumn("Status", value: \.status) { row in
                        Text(row.status)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .foregroundStyle(.green)
                            .background(Color.green.opacity(0.14), in: .capsule)
                    }
                }
                .frame(minHeight: 190)
                .higProbe("data_table_pipelines", kind: "Table", label: "GPU Pipelines")
            } label: {
                Label("Sortable Multi-Column Table", systemImage: "tablecells")
            }
            .higProbe("box_data_table", kind: "GroupBox", label: "Sortable Multi-Column Table")

            GroupBox {
                List {
                    OutlineGroup(treeNodes, children: \.children) { item in
                        HStack {
                            Label {
                                Text(item.name)
                            } icon: {
                                Image(systemName: item.symbol)
                                    .foregroundStyle(item.tint)
                            }
                            Spacer()
                            Text(item.sizeText)
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(minHeight: 200)
                .higProbe("outline_list_workspace", kind: "OutlineList", label: "Workspace Hierarchy")
            } label: {
                Label("Expandable Outline Hierarchy", systemImage: "list.bullet.indent")
            }
            .higProbe("box_outline_hierarchy", kind: "GroupBox", label: "Expandable Outline Hierarchy")
        }
        .padding(20)
    }

    private var compactCollectionsLayout: some View {
        List {
            Section("Workspace Tree (Disclosure)") {
                DisclosureGroup(isExpanded: $cratesExpanded) {
                    ForEach(treeNodes[0].children ?? []) { child in
                        HStack {
                            Label {
                                Text(child.name)
                            } icon: {
                                Image(systemName: child.symbol)
                                    .foregroundStyle(child.tint)
                            }
                            Spacer()
                            Text(child.sizeText)
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                } label: {
                    Label("crates/tessera-components", systemImage: "folder.fill")
                }
                .higProbe("compact_disclosure_tree", kind: "DisclosureGroup", label: "crates/tessera-components")

                HStack {
                    Label("pipelines/liquid_glass.wgsl", systemImage: "function")
                    Spacer()
                    Text("11.4 KB")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }

            Section("GPU Render Pipelines") {
                ForEach(rows) { row in
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(row.pipeline)
                                .font(.body.weight(.medium))
                            Text(row.category)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 3) {
                            Text(String(format: "%.2f ms", row.frameTimeMs))
                                .font(.subheadline.monospacedDigit())
                            Text(row.status)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.green)
                        }
                    }
                    .higProbe("list_row_\(row.id)", kind: "ListRow", label: row.pipeline)
                }
            }
        }
        .higProbe("compact_collections_list", kind: "GroupedList")
    }
}
