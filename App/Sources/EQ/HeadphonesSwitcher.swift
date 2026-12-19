import SwiftUI

/// "Listening on: <name> ▾": which of the output's headphones are plugged in.
/// An analog plug reports no identity, so the user picks. Shown only for
/// outputs that hold headphones (wired, USB, other; `showsHeadphonesSwitcher`).
///
/// The menu lists the headphones (Default first, the active one checked),
/// then "Add headphones…", and for anything but Default "Rename…" and
/// "Delete…". Delete asks first: it is the one confirmation dialog, because it
/// removes those headphones' correction and their own Custom sound for good
/// (a named preset they used stays). Every failure goes to
/// the EQ screen's status line.
struct HeadphonesSwitcher: View {
    @ObservedObject var model: AppModel
    @State private var adding = false
    @State private var renaming: HeadphonesTarget?
    @State private var deleting: HeadphonesTarget?

    var body: some View {
        Menu {
            ForEach(model.headphones) { headphones in
                Button {
                    model.selectHeadphones(headphones.id)
                } label: {
                    if headphones.id == model.activeHeadphonesId {
                        Label(headphones.name, systemImage: "checkmark")
                    } else {
                        Text(headphones.name)
                    }
                }
            }
            Divider()
            Button {
                adding = true
            } label: {
                Label("添加耳机…", systemImage: "plus")
            }
            if let active = activeTarget {
                Button {
                    renaming = active
                } label: {
                    Label("重命名…", systemImage: "pencil")
                }
                Button(role: .destructive) {
                    deleting = active
                } label: {
                    Label("删除…", systemImage: "trash")
                }
            }
        } label: {
            Text("当前耳机：\(model.activeHeadphonesName) ▾")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Theme.secondaryAccent)
                .lineLimit(1)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("当前耳机")
        .accessibilityValue(model.activeHeadphonesName)
        .accessibilityHint("切换耳机")
        .sheet(isPresented: $adding) {
            NameSheet(title: "添加耳机", actionTitle: "添加", initialName: "") { name in
                // Closes either way; a refusal or failure shows on the status line.
                model.addHeadphones(named: name)
                return nil
            }
        }
        .background(
            // A second sheet on the same view is ignored on iOS 15; hosting it
            // on a background view keeps both working.
            Color.clear.sheet(item: $renaming) { target in
                NameSheet(
                    title: "重命名耳机", actionTitle: "重命名", initialName: target.name
                ) { name in
                    model.renameHeadphones(target.id, to: name)
                    return nil
                }
            }
        )
        .confirmationDialog(
            "删除 \u{201C}\(deleting?.name ?? "")\u{201D}？", isPresented: isDeleting,
            titleVisibility: .visible, presenting: deleting
        ) { target in
            Button("删除", role: .destructive) { model.deleteHeadphones(target.id) }
        } message: { _ in
            Text(
                "这副耳机和它自己的“自定义”音效会被删掉，改用“默认”。它用过的具名预设会保留。这个没法撤销。"
            )
        }
    }

    /// The active headphones, when they are a stored entry (not Default).
    private var activeTarget: HeadphonesTarget? {
        guard let id = model.activeHeadphonesId else { return nil }
        return HeadphonesTarget(id: id, name: model.activeHeadphonesName)
    }

    private var isDeleting: Binding<Bool> {
        Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })
    }
}

/// The headphones a menu item acted on, kept while its sheet or dialog is open.
private struct HeadphonesTarget: Identifiable {
    let id: String
    let name: String
}
