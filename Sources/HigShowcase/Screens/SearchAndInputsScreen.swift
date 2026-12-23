import SwiftUI

public struct SearchAndInputsScreen: View {
    @State private var searchQuery = "glassEffect"
    @State private var searchScope = "All"
    @State private var projectTitle = "Tessera HIG Component Suite"
    @State private var bundleIdentifier = "ui.tessera.showcase"
    @State private var emptyPlaceholderField = ""
    @State private var apiToken = "sk_live_tessera_9842"
    @State private var releaseNotes = """
    • Adopted Liquid Glass navigation chrome with adaptive specular highlights.
    • Unified semantic typography metrics across macOS 27 and iOS 27.
    • Added rubber-band scroll physics and keyboard focus ring transitions.
    """

    private let scopes = ["All", "Controls", "Shaders", "Tokens"]

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                activeSearchTokensCard
                textFieldsCard
                multilineEditorCard
            }
            .padding(20)
        }
        .searchable(text: $searchQuery, prompt: "Search HIG components, symbols, tokens")
        .searchScopes($searchScope) {
            ForEach(scopes, id: \.self) { scope in
                Text(scope).tag(scope)
            }
        }
        .higProbe("inputs_scroll", kind: "ScrollView")
    }

    private var activeSearchTokensCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    tokenChip(symbol: "sparkles", text: "Material: Glass", tint: .cyan)
                    tokenChip(symbol: "paintbrush.fill", text: "Platform: 27", tint: .indigo)
                    tokenChip(symbol: "checkmark.seal.fill", text: "Verified", tint: .green)
                    Spacer(minLength: 0)
                }
                .higProbe("search_token_bar", kind: "TokenRow")

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    suggestionRow(
                        symbol: "rectangle.on.rectangle.circle.fill",
                        title: "GlassEffectContainer",
                        detail: "Combines and morphs nearby Liquid Glass elements"
                    )
                    suggestionRow(
                        symbol: "capsule.lefthalf.filled",
                        title: "GlassButtonStyle (.glass / .glassProminent)",
                        detail: "Context-aware translucent button artwork"
                    )
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Search Tokens & Matching Symbols", systemImage: "sparkle.magnifyingglass")
        }
        .higProbe("box_search_tokens", kind: "GroupBox", label: "Search Tokens & Matching Symbols")
    }

    private func tokenChip(symbol: String, text: String, tint: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.caption2.weight(.semibold))
            Text(text)
                .font(.caption.weight(.medium))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .foregroundStyle(tint)
        .background(tint.opacity(0.14), in: .capsule)
    }

    private func suggestionRow(symbol: String, title: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "arrow.up.left")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }

    private var textFieldsCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Project Name")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    TextField("Enter project title", text: $projectTitle)
                        .textFieldStyle(.roundedBorder)
                        .higProbe("textfield_project_title", kind: "TextField", label: "Project Name")
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Bundle Identifier")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    TextField("com.example.app", text: $bundleIdentifier)
                        .textFieldStyle(.roundedBorder)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                        .higProbe("textfield_bundle_id", kind: "TextField", label: "Bundle Identifier")
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Optional Tagline (Placeholder State)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    TextField("Add a concise human-readable summary…", text: $emptyPlaceholderField)
                        .textFieldStyle(.roundedBorder)
                        .higProbe("textfield_placeholder", kind: "TextField", label: "Optional Tagline")
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Signing Token (SecureField)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    SecureField("API secret key", text: $apiToken)
                        .textFieldStyle(.roundedBorder)
                        .higProbe("securefield_token", kind: "SecureField", label: "Signing Token")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Text Fields & Secure Inputs", systemImage: "character.cursor.ibeam")
        }
        .higProbe("box_text_fields", kind: "GroupBox", label: "Text Fields & Secure Inputs")
    }

    private var multilineEditorCard: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 8) {
                TextEditor(text: $releaseNotes)
                    .font(.body)
                    .frame(minHeight: 112)
                    .padding(6)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(.quaternary, lineWidth: 1)
                    )
                    .higProbe("texteditor_release_notes", kind: "TextEditor", label: "Release Notes")

                HStack {
                    Text("Supports rich paste, selection affinity, and IME composition.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(releaseNotes.count) chars")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Multiline Text Editor", systemImage: "doc.text.fill")
        }
        .higProbe("box_text_editor", kind: "GroupBox", label: "Multiline Text Editor")
    }
}
