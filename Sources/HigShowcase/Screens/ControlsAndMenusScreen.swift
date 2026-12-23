import SwiftUI

public struct ControlsAndMenusScreen: View {
    @State private var boldEnabled = true
    @State private var italicEnabled = false
    @State private var notificationsOn = true
    @State private var syncDesktop = true
    @State private var syncDocuments = false
    @State private var alignmentChoice = "Center"
    @State private var sortOrder = "Modified"

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                buttonHierarchyBox
                controlSizesBox
                menusAndControlGroupsBox
                choiceControlsBox
            }
            .padding(20)
        }
        .higProbe("controls_scroll", kind: "ScrollView")
    }

    private var buttonHierarchyBox: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                Text("Buttons communicate action prominence through fill, border, and semantic role.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ViewThatFits(in: .horizontal) {
                    buttonRowContent
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            Button("Publish Release") {}
                                .buttonStyle(.borderedProminent)
                            Button("Save Draft") {}
                                .buttonStyle(.bordered)
                            Button("Revert") {}
                                .buttonStyle(.borderless)
                        }
                        HStack(spacing: 12) {
                            Button("Delete Archive", role: .destructive) {}
                                .buttonStyle(.borderedProminent)
                            Button("Disabled", action: {})
                                .buttonStyle(.bordered)
                                .disabled(true)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Button Styles & Semantic Roles", systemImage: "hand.tap.fill")
        }
        .higProbe("box_button_hierarchy", kind: "GroupBox", label: "Button Styles & Semantic Roles")
    }

    private var buttonRowContent: some View {
        HStack(spacing: 12) {
            Button("Publish Release") {}
                .buttonStyle(.borderedProminent)
                .higProbe("btn_bordered_prominent", kind: "Button", label: "Publish Release")

            Button("Save Draft") {}
                .buttonStyle(.bordered)
                .higProbe("btn_bordered", kind: "Button", label: "Save Draft")

            Button("Revert") {}
                .buttonStyle(.borderless)
                .higProbe("btn_borderless", kind: "Button", label: "Revert")

            Button("Delete Archive", role: .destructive) {}
                .buttonStyle(.borderedProminent)
                .higProbe("btn_destructive", kind: "Button", label: "Delete Archive")

            Button("Disabled") {}
                .buttonStyle(.bordered)
                .disabled(true)
                .higProbe("btn_disabled", kind: "Button", label: "Disabled")
        }
    }

    private var controlSizesBox: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 14) {
                Text("Standard HIG control sizes scale padding, corner radius, and label typography harmoniously.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(alignment: .center, spacing: 12) {
                    Button("Mini") {}
                        .buttonStyle(.borderedProminent)
                        .controlSize(.mini)
                        .higProbe("btn_size_mini", kind: "Button", label: "Mini")

                    Button("Small") {}
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                        .higProbe("btn_size_small", kind: "Button", label: "Small")

                    Button("Regular") {}
                        .buttonStyle(.borderedProminent)
                        .controlSize(.regular)
                        .higProbe("btn_size_regular", kind: "Button", label: "Regular")

                    Button("Large") {}
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .higProbe("btn_size_large", kind: "Button", label: "Large")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Control Size Scale", systemImage: "textformat.size")
        }
        .higProbe("box_control_sizes", kind: "GroupBox", label: "Control Size Scale")
    }

    private var menusAndControlGroupsBox: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 16) {
                    ControlGroup {
                        Button {
                        } label: {
                            Label("Back", systemImage: "chevron.backward")
                        }
                        Button {
                        } label: {
                            Label("Forward", systemImage: "chevron.forward")
                        }
                        Button {
                        } label: {
                            Label("Reload", systemImage: "arrow.clockwise")
                        }
                    }
                    .higProbe("control_group_nav", kind: "ControlGroup", label: "NavigationGroup")

                    Menu {
                        Section("Sort By") {
                            Button {
                                sortOrder = "Modified"
                            } label: {
                                Label("Date Modified", systemImage: "clock")
                            }
                            Button {
                                sortOrder = "Name"
                            } label: {
                                Label("Name", systemImage: "textformat")
                            }
                        }
                        Divider()
                        Button(role: .destructive) {
                        } label: {
                            Label("Clear Recents", systemImage: "trash")
                        }
                    } label: {
                        Label("Sort: \(sortOrder)", systemImage: "arrow.up.arrow.down.circle")
                    }
                    .buttonStyle(.bordered)
                    .higProbe("menu_sort", kind: "Menu", label: "Sort Menu")

                    #if os(macOS)
                    HelpLink(destination: URL(string: "https://developer.apple.com/design/human-interface-guidelines")!)
                        .higProbe("help_link_macos", kind: "HelpLink")
                    #endif

                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Control Groups & Pull-Down Menus", systemImage: "filemenu.and.selection")
        }
        .higProbe("box_menus_control_groups", kind: "GroupBox", label: "Control Groups & Pull-Down Menus")
    }

    private var choiceControlsBox: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 16) {
                    Toggle("Live Notifications", isOn: $notificationsOn)
                        .toggleStyle(.switch)
                        .higProbe("toggle_switch_style", kind: "SwitchToggle", label: "Live Notifications")

                    Toggle(isOn: $boldEnabled) {
                        Label("Bold", systemImage: "bold")
                    }
                    .toggleStyle(.button)
                    .higProbe("toggle_button_bold", kind: "ButtonToggle", label: "Bold")

                    Toggle(isOn: $italicEnabled) {
                        Label("Italic", systemImage: "italic")
                    }
                    .toggleStyle(.button)
                    .higProbe("toggle_button_italic", kind: "ButtonToggle", label: "Italic")
                }

                Picker("Alignment", selection: $alignmentChoice) {
                    Text("Leading").tag("Leading")
                    Text("Center").tag("Center")
                    Text("Trailing").tag("Trailing")
                }
                .pickerStyle(.segmented)
                .higProbe("picker_alignment_segmented", kind: "SegmentedPicker", label: "Alignment")

                #if os(macOS)
                Divider()
                HStack(alignment: .top, spacing: 32) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("iCloud Folders (Checkbox)")
                            .font(.subheadline.weight(.medium))
                        Toggle("Desktop & Workspace", isOn: $syncDesktop)
                            .toggleStyle(.checkbox)
                            .higProbe("toggle_checkbox_desktop", kind: "CheckboxToggle", label: "Desktop & Workspace")
                        Toggle("Documents Archive", isOn: $syncDocuments)
                            .toggleStyle(.checkbox)
                            .higProbe("toggle_checkbox_documents", kind: "CheckboxToggle", label: "Documents Archive")
                    }

                    Picker("Sort Direction", selection: $sortOrder) {
                        Text("Date Modified").tag("Modified")
                        Text("Alphabetical").tag("Name")
                        Text("File Size").tag("Size")
                    }
                    .pickerStyle(.radioGroup)
                    .higProbe("picker_radio_group", kind: "RadioGroupPicker", label: "Sort Direction")
                }
                #endif
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 4)
        } label: {
            Label("Toggles & Selection Pickers", systemImage: "checkmark.circle.fill")
        }
        .higProbe("box_choice_controls", kind: "GroupBox", label: "Toggles & Selection Pickers")
    }
}
