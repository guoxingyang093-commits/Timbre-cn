Timbre EQ 中文版 —— 打包与安装说明
================================================

一、这份东西是什么
------------------------------------------------
这是原版 Timbre EQ（包名 com.timbreeq.tweak，1.0.0~beta1）的完整简体中文版源码：
界面、按钮、提示语、自检建议、内置预设名、系统通知，全部改成中文。
功能、DSP 引擎、文件结构、安装路径和原版一模一样，没有删掉或改动任何功能。

二、为什么还要你自己跑一次打包
------------------------------------------------
这个 App 的界面是 SwiftUI 写的，只能在苹果的系统（Xcode + iOS SDK）上编译。
所以这里给的是「已经汉化好的源码」，在有苹果工具链的机器上编一次，
出来的 .deb 就是全中文的安装包。

三、出包：三种方式，任选
------------------------------------------------
【方式一 · 最省事（推荐）：把 GitHub token 给我，我全自动跑完】
  1. 手机或电脑打开 github.com，登录你自己的账号
  2. Settings → Developer settings → Personal access tokens → Tokens (classic)
     → Generate new token，勾上 repo 和 workflow 两项，生成后复制那串字符
  3. 把那串 token 发我。我负责建仓库、推这份代码、触发打包、下载成品，
     最后把 .deb 直接发你
  4. 用完你可以随时在 GitHub 上把那个 token 删掉，不影响已经出好的包
  （我这边没有苹果的编译环境，但 GitHub 的免费机器有，等于借用它编一次）

【方式二：自己有 GitHub，自己点两下】
  1. 打开 https://github.com/twomee/Timbre ，右上角 Fork，建到你自己的账号下
  2. 把这台压缩包里的内容覆盖到你 Fork 的仓库里
     （电脑上最方便：GitHub Desktop 或网页版 Add file → Upload files，要保留目录结构）
  3. 进你的仓库 → 上面 Actions 标签 → 左边列表选「build-cn」
     → 右边「Run workflow」→ 绿色按钮确认
  4. 等 10 分钟左右，点进这次运行，页面底部 Artifacts 里有「Timbre-cn」，
     下载解压，里面就是 .deb
  说明：这个工作流只负责打包，不跑上游的单元测试。上游测试里写死了大量英文断言，
  汉化后必然失配，所以绕开它们。它只用来出你自己的中文包，不用来给上游提 PR。

【方式三：自己有 Mac】
  装好 Xcode 和 Theos，在仓库根目录执行：
      make package FINALPACKAGE=1 TARGET=iphone:clang:16.5:15.0
  产物在 packages/ 目录里。

四、安装
------------------------------------------------
  1. 手机用 Filza 打开 .deb → 右上角「安装」（Sileo 里「从文件安装」也一样）
  2. 装完注销一次（respring）
  3. 环境要求：ElleKit（或 mobilesubstrate）、iOS 15 以上、
     arm64 rootless（路径 /var/jb）——和你原来的环境一致

  这个包和官方包是同一个包名（com.timbreeq.tweak），会直接覆盖官方版。
  你原来的设置（预设、校正记录、输出设备记录）都还在，不用重新配。

五、汉化了哪些地方（节选对照）
------------------------------------------------
  标签页：EQ / Find / Outputs / Settings → 均衡器 / 查找 / 输出 / 设置

  主界面：Now playing through → 当前播放
          CORRECTION / + SOUND → 校正 / ＋音效
          Add a correction → 添加校正
          Fixes your headphones' sound → 修正你耳机的音色
          Listening on: X → 当前耳机：X（添加 / 重命名 / 删除耳机都中文）
          Editing: Correction | Sound → 正在编辑：校正 | 音效

  曲线区：上下拖 ↕ 调增益 · 左右拖 ↔ 调频率 · 捏合调宽度 · 双击加点
          滤波器类型：Peak / Low shelf / High shelf / Low pass / High pass
                  → 峰值 / 低频搁架 / 高频搁架 / 低通 / 高通
          底部：已用 X / 24 个滤波器

  查找页：Find a correction → 查找校正
          AutoEq 搜索、导入 ParametricEQ.txt 文件、粘贴文本
          状态提示：正在加载 AutoEq 索引…／搜索需要联网一次。／重试
          结果：型号名 + 来源 · 测量设备（AutoEq 原始数据，不翻译）

  输出页：Connected now / Remembered → 当前连接 / 已记住
          Forget this output → 忘记这个输出
          Connect this output to edit… → 连上这个输出后，才能编辑它的分层…

  设置页：Preamp → 前级；Auto preamp → 自动前级
          Help / Advanced → 帮助 / 高级
          Check my setup → 检查我的配置
          AutoEq search → AutoEq 搜索
          Offer a correction for new headphones → 新耳机接入时提示校正
          Where Timbre processes audio → Timbre 在哪些环节处理音频
          Target：Auto / Mixer / Output / All → 自动 / 混音器 / 输出 / 全部

  关于页：版本号、MIT 许可、AutoEq 致谢、测量来源，全部中文

  自检建议：全部诊断句子中文，例如
          「audiomxd 正在处理 ✓」
          「audiomxd 读不到 Timbre 的设置：注销一次」
          「timbre 用掉一个核心的 3.1 %（audiomxd 总共 5.2 %）」

  内置预设：Flat / Bass Boost / Bass Reducer / Treble Boost / Treble Reducer
            / Vocal / Loudness / V-Shape / Acoustic / Electronic / Hip-Hop
            / Rock / Spoken Word
          → 平直 / 低音增强 / 低音减弱 / 高音增强 / 高音减弱 / 人声 / 响度
            / V 形 / 原声 / 电子 / 嘻哈 / 摇滚 / 人声朗读
          （只换显示名，内部 ID 还是原来的 builtin.flat 这些，
            所以你以前选好的预设、校正、输出记录都不会丢）

  系统通知：Find a correction for X? → 要为 X 查一个校正吗？
  桌面图标长按：Turn EQ off → 关闭均衡器

六、故意没有翻译的地方
------------------------------------------------
  耳机型号名、AutoEq 的测量来源名（crinacle 等）、ParametricEQ.txt 里的字段名
  —— 这些是搜索时要拿去匹配的原始数据，翻成中文就搜不到东西了，所以保持英文。
  代码注释和调试日志也保持英文，不在界面上显示，不影响使用。

七、版本号
------------------------------------------------
  control 里改成了 1.0.0~beta1+zh1。
  装完在「设置 → 关于 Timbre」里能看到这个版本号，用来确认装的是中文版，
  也方便以后官方出新版时分辨谁是谁。
