import SwiftUI

/// About: the licence and the credit for the correction data: AutoEq, and
/// every measurement source in the index on this device. Timbre shows other
/// projects' names only as credits and sources, never as its own.
struct AboutView: View {
    static let autoEqURL = URL(string: "https://github.com/jaakkopasanen/AutoEq")!
    @ObservedObject var find: FindModel

    /// Where corrections come from, true for the build: the AUTOEQ_SEARCH=0
    /// build cannot fetch anything, so it only names pasting and importing.
    private static let source =
        BuildFeatures.autoEqSearch
        ? "校正来自 Jaakko Pasanen 的 AutoEq 项目。"
        : "校正是粘贴或导入进来的，通常来自 Jaakko Pasanen 的 AutoEq 项目。"
    private static let dataUse =
        BuildFeatures.autoEqSearch
        ? "测量数据归各自的来源所有；Timbre 只在你请求时获取，从不重新分发。"
        : "测量数据归各自的来源所有。这个版本不联网获取：每个校正都由你粘贴或导入，Timbre 从不重新分发。"

    private var version: String {
        PackageVersion.current() ?? ""
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Timbre").font(.system(size: 20, weight: .bold))
                        if !version.isEmpty {
                            Text("版本 \(version)").font(.system(size: 12)).opacity(0.6)
                        }
                        Text("系统级均衡器，MIT 许可下的自由软件。")
                            .font(.system(size: 13))
                            .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .timbreCard()

                    SectionLabel("耳机校正")
                    VStack(alignment: .leading, spacing: 6) {
                        Text(Self.source)
                            .font(.system(size: 13))
                        Text("AutoEq 的代码采用 MIT 许可。")
                            .font(.system(size: 13))
                        Link("github.com/jaakkopasanen/AutoEq", destination: Self.autoEqURL)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(Theme.secondaryAccent)
                        Text("你导入的校正会保留它自己的来源名。")
                            .font(.system(size: 13))
                        Text(Self.dataUse)
                            .font(.system(size: 13))
                        Text("Timbre 与 AutoEq 以及任何测量来源都没有关联。")
                            .font(.system(size: 11))
                            .opacity(0.6)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .timbreCard()

                    if BuildFeatures.autoEqSearch {
                        sourcesSection
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
            }
        }
        // Reads the index already on the device, once per launch; never a request.
        .onAppear { find.loadCredits() }
        .navigationTitle("关于")
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Every source in the cached index; a build without search has none.
    @ViewBuilder private var sourcesSection: some View {
        SectionLabel("测量来源")
        VStack(alignment: .leading, spacing: 4) {
            if find.sourcesForCredits.isEmpty {
                Text(
                    "AutoEq 搜索加载完索引后，来源会列在这里。"
                )
                .font(.system(size: 12))
                .opacity(0.6)
            } else {
                ForEach(find.sourcesForCredits, id: \.self) { source in
                    Text(source).font(.system(size: 13))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .timbreCard()
    }
}
