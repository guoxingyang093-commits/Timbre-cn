import SwiftUI

/// The Sound row: "None" (Flat), the built-ins, the user presets, and
/// "＋ Save as…" which asks for a name and saves the current Sound. A user
/// preset's chip has a long-press menu: Rename… (a sheet) and Delete… (the one
/// confirmation dialog the app shows, because it cannot be undone). A failed
/// rename or delete is shown on the EQ screen's status line.
struct SoundChipsRow: View {
    @ObservedObject var model: AppModel
    @State private var naming = false
    @State private var renaming: PresetTarget?
    @State private var deleting: PresetTarget?

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("音效 · 作用于 \(model.targetName)")
                .font(.system(size: 11))
                .opacity(0.6)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(chips, id: \.presetId) { chip in
                        chipView(chip)
                    }
                    Chip(title: "＋ 另存为…", isOn: false) { naming = true }
                }
                .padding(.vertical, 2)
            }
            .sheet(item: $renaming) { target in
                NameSheet(
                    title: "重命名音效", actionTitle: "重命名", initialName: target.name
                ) { name in
                    // Closes either way; a refusal or failure shows on the status line.
                    model.renamePreset(target.id, to: name)
                    return nil
                }
            }
        }
        .sheet(isPresented: $naming) {
            NameSheet(title: "音效另存为", actionTitle: "保存", initialName: "") {
                name in
                if model.saveSoundAs(name: name) { return nil }
                let message = model.status?.message
                model.status = nil  // shown in the sheet, not also behind it
                return message
            }
        }
        .confirmationDialog(
            "删除 \u{201C}\(deleting?.name ?? "")\u{201D}？", isPresented: isDeleting,
            titleVisibility: .visible, presenting: deleting
        ) { target in
            Button("删除", role: .destructive) { model.deletePreset(target.id) }
        } message: { _ in
            Text("用到它的输出和耳机会退回“平直”。这个没法撤销。")
        }
    }

    @ViewBuilder
    private func chipView(_ chip: SoundChip) -> some View {
        let button = Chip(title: chip.title, isOn: chip.isSelected) {
            model.selectSound(chip.presetId)
        }
        if chip.canRename || chip.canDelete {
            button.contextMenu {
                if chip.canRename {
                    Button {
                        renaming = PresetTarget(chip)
                    } label: {
                        Label("重命名…", systemImage: "pencil")
                    }
                }
                if chip.canDelete {
                    Button(role: .destructive) {
                        deleting = PresetTarget(chip)
                    } label: {
                        Label("删除…", systemImage: "trash")
                    }
                }
            }
        } else {
            button
        }
    }

    private var isDeleting: Binding<Bool> {
        Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } })
    }

    private var chips: [SoundChip] {
        SoundChips.chips(
            presets: model.presets, selectedId: model.soundPresetId,
            selectedName: model.soundPresetName)
    }
}

/// The preset a menu acted on.
private struct PresetTarget: Identifiable {
    let id: String
    let name: String

    init(_ chip: SoundChip) {
        id = chip.presetId
        name = chip.title
    }
}

private struct Chip: View {
    let title: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(isOn ? .white : Color(white: 0.82))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isOn ? Theme.accent : Color.white.opacity(0.07)))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
