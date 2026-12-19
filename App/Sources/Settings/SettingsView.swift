import SwiftUI

/// The Settings tab: the master switch, the preamp, AutoEq search, the
/// new-headphones offer (with its permission card), "Check my setup",
/// Advanced and About.
struct SettingsView: View {
    @ObservedObject var model: AppModel
    @ObservedObject var check: CheckSetupModel
    @ObservedObject var find: FindModel
    @ObservedObject var permission: NotificationPermissionModel

    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        MasterSwitchCard(model: model)
                        SectionLabel("前级")
                        PreampCard(model: model)
                        if BuildFeatures.autoEqSearch {
                            SectionLabel("查找")
                            AutoEqSearchCard(find: find)
                            NewDeviceOfferCard(model: model, permission: permission)
                        }
                        SectionLabel("帮助")
                        LinkCard(title: "检查我的配置", systemImage: "stethoscope") {
                            CheckSetupView(model: model, check: check)
                        }
                        SectionLabel("高级")
                        AdvancedCard(model: model)
                        LinkCard(title: "关于 Timbre", systemImage: "info.circle") {
                            AboutView(find: find)
                        }
                        .padding(.top, 6)
                        if let status = model.status {
                            StatusLine(status: status) { model.status = nil }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("设置")
        }
        .navigationViewStyle(.stack)
    }
}

/// The master switch (`enabled`): off bypasses every output. The same switch
/// is on the app icon as a quick action, for when the app won't open.
private struct MasterSwitchCard: View {
    @ObservedObject var model: AppModel

    var body: some View {
        Toggle(isOn: Binding(get: { model.globals.enabled }, set: model.setMasterEnabled)) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Timbre 均衡器").font(.system(size: 14, weight: .semibold))
                Text(
                    "关掉后所有输出都原样通过，不做处理。"
                        + "长按桌面图标也能开关。"
                )
                .font(.system(size: 11))
                .opacity(0.65)
                if model.output.isCallRoute {
                    // Stored now, published when the call ends.
                    Text(EQText.callNotice)
                        .font(.system(size: 11))
                        .foregroundColor(Theme.secondaryAccent)
                }
            }
        }
        .tint(Theme.accent)
        .padding(12)
        .timbreCard()
    }
}

/// "AutoEq search": app-local, on by default. Off hides the search field and
/// makes no request; importing still works.
private struct AutoEqSearchCard: View {
    @ObservedObject var find: FindModel

    var body: some View {
        Toggle(isOn: Binding(get: { find.searchEnabled }, set: find.setSearchEnabled)) {
            VStack(alignment: .leading, spacing: 2) {
                Text("AutoEq 搜索").font(.system(size: 14, weight: .semibold))
                Text(
                    "到 AutoEq 的 GitHub 上查校正。除了要查的文件名，不上传任何东西。"
                )
                .font(.system(size: 11))
                .opacity(0.65)
            }
        }
        .tint(Theme.accent)
        .padding(12)
        .timbreCard()
    }
}

/// "Offer a correction for new headphones" (the shared global SpringBoard
/// reads), and under it, while iOS has no answer yet, the non-modal permission
/// card. The system alert is only ever shown from a tap here: the card's
/// Allow, or turning the switch on.
private struct NewDeviceOfferCard: View {
    @ObservedObject var model: AppModel
    @ObservedObject var permission: NotificationPermissionModel

    private var offerEnabled: Bool { model.globals.offerCorrectionForNewDevices }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: Binding(get: { offerEnabled }, set: setOffer)) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("新耳机接入时提示校正")
                        .font(.system(size: 14, weight: .semibold))
                    Text(
                        "新的 USB 或蓝牙耳机第一次连上时，Timbre 会发一条通知，"
                            + "问你要不要查一个校正。"
                    )
                    .font(.system(size: 11))
                    .opacity(0.65)
                }
            }
            .tint(Theme.accent)
            if permission.showsCard(offerEnabled: offerEnabled) {
                permissionCard
            } else if permission.showsDeniedNote(offerEnabled: offerEnabled) {
                Text("Timbre 的通知权限没开。去 iOS 设置里打开，才会收到提示。")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.secondaryAccent)
            }
        }
        .padding(12)
        .timbreCard()
    }

    private var permissionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("新耳机接入时发通知", systemImage: "bell.badge")
                .font(.system(size: 13, weight: .semibold))
            HStack(spacing: 10) {
                Button("允许") { Task { await permission.allow() } }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                Button("以后再说", action: permission.notNow)
                    .buttonStyle(.bordered)
            }
            .font(.system(size: 13, weight: .semibold))
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Theme.accent.opacity(0.14)))
    }

    private func setOffer(_ on: Bool) {
        model.setOfferCorrectionForNewDevices(on)
        Task { await permission.offerSettingChanged(model.globals.offerCorrectionForNewDevices) }
    }
}

/// Auto preamp, and with it off the manual preamp slider (-24...+6 dB, 0.1 dB steps).
private struct PreampCard: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: Binding(get: { model.globals.autoPreamp }, set: model.setAutoPreamp)) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("自动前级").font(.system(size: 14, weight: .semibold))
                    Text("按曲线里最高的那段提升把音量压下来，避免削波。")
                        .font(.system(size: 11))
                        .opacity(0.65)
                }
            }
            .tint(Theme.accent)
            if !model.globals.autoPreamp {
                HStack {
                    Text("前级").font(.system(size: 13))
                    Spacer()
                    Text(EQText.gain(model.globals.preamp))
                        .font(.system(size: 13, weight: .semibold).monospacedDigit())
                        .foregroundColor(Theme.secondaryAccent)
                }
                Slider(
                    value: Binding(
                        get: { model.globals.preamp },
                        set: { model.setPreamp($0, phase: .changed) }),
                    in: GlobalSettings.preampRange, step: 0.1,
                    label: { Text("前级") },
                    minimumValueLabel: { Text("−24").font(.system(size: 10)).opacity(0.6) },
                    maximumValueLabel: { Text("+6").font(.system(size: 10)).opacity(0.6) },
                    onEditingChanged: { editing in
                        // The release is published at once, never one throttle step behind.
                        if !editing { model.setPreamp(model.globals.preamp, phase: .ended) }
                    }
                )
                .tint(Theme.accent)
            }
        }
        .padding(12)
        .timbreCard()
    }
}

/// Target and the daemon switches: for diagnosing an unusual setup.
private struct AdvancedCard: View {
    @ObservedObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Timbre 在哪些环节处理音频")
                .font(.system(size: 13, weight: .semibold))
            Picker(
                "目标",
                selection: Binding(get: { model.globals.target }, set: model.setTarget)
            ) {
                ForEach(ProcessingTarget.allCases, id: \.self) { target in
                    Text(target.title).tag(target)
                }
            }
            .pickerStyle(.segmented)
            Text("自动 适合大多数人。全部 可能会把音频处理两遍。")
                .font(.system(size: 11))
                .opacity(0.65)
            Divider().opacity(0.3)
            switchRow("audiomxd", isOn: model.globals.audiomxd) {
                model.setDaemon(.audiomxd, on: $0)
            }
            switchRow("mediaserverd", isOn: model.globals.mediaserverd) {
                model.setDaemon(.mediaserverd, on: $0)
            }
            switchRow("详细日志", isOn: model.globals.verbose, set: model.setVerbose)
        }
        .padding(12)
        .timbreCard()
    }

    private func switchRow(_ title: String, isOn: Bool, set: @escaping (Bool) -> Void)
        -> some View
    {
        Toggle(title, isOn: Binding(get: { isOn }, set: set))
            .font(.system(size: 13))
            .tint(Theme.accent)
    }
}

/// A card that opens another page.
private struct LinkCard<Destination: View>: View {
    let title: String
    let systemImage: String
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        NavigationLink(destination: destination()) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .foregroundColor(Theme.secondaryAccent)
                    .frame(width: 22)
                Text(title).font(.system(size: 14, weight: .semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .opacity(0.4)
            }
            .padding(12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .timbreCard()
    }
}
