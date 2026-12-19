import Foundation

/// The words and numbers of the EQ screen, kept out of the views so they are tested.
public enum EQText {
    public static let callNotice = "通话结束后生效。"
    public static let noCorrection = "无"
    public static let unnamedCorrection = "导入"

    public static func typeName(_ type: FilterType) -> String {
        switch type {
        case .peak: return "峰值"
        case .lowShelf: return "低频搁架"
        case .highShelf: return "高频搁架"
        case .lowPass: return "低通"
        case .highPass: return "高通"
        }
    }

    /// "125 Hz", "6.57 kHz": three significant digits.
    public static func frequency(_ hz: Double) -> String {
        if hz < 100 { return String(format: "%.1f Hz", hz) }
        if hz < 999.5 { return String(format: "%.0f Hz", hz) }
        if hz < 9995 { return String(format: "%.2f kHz", hz / 1000) }
        return String(format: "%.1f kHz", hz / 1000)
    }

    /// "+3.6 dB", "-2.0 dB"; a value that rounds to zero is "0.0 dB".
    public static func gain(_ db: Double) -> String {
        let rounded = (db * 10).rounded() / 10
        if rounded == 0 { return "0.0 dB" }
        return String(format: "%+.1f dB", rounded)
    }

    /// "Peak · 6.57 kHz".
    public static func title(_ filter: EQFilter) -> String {
        "\(typeName(filter.type)) · \(frequency(filter.freq))"
    }

    /// "+3.6 dB Q 0.38". Pass filters have no gain, so it is left out.
    public static func values(_ filter: EQFilter) -> String {
        let q = String(format: "Q %.2f", filter.q)
        switch filter.type {
        case .lowPass, .highPass: return q
        case .peak, .lowShelf, .highShelf: return "\(gain(filter.gain)) \(q)"
        }
    }

    /// "Peak · 6.57 kHz +3.6 dB Q 0.38".
    public static func describe(_ filter: EQFilter) -> String {
        "\(title(filter)) \(values(filter))"
    }

    public static func filterCount(_ count: Int) -> String {
        count == 1 ? "1 个滤波器" : "\(count) 个滤波器"
    }

    /// The Correction row's name: its source, "Imported" without one, "None" without a correction.
    public static func correctionName(_ correction: Correction?) -> String {
        guard let correction else { return noCorrection }
        let source = correction.source?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return source.isEmpty ? unnamedCorrection : source
    }

    /// Filters that count against the 24 (`FilterBudget.cost`), both layers.
    public static func budgetTotal(correction: [EQFilter], sound: [EQFilter]) -> Int {
        FilterBudget.cost(correction) + FilterBudget.cost(sound)
    }

    public static func footer(total: Int) -> String {
        "已用 \(total) / \(FilterBudget.limit) 个滤波器。"
    }

    /// The Outputs list's one-line summary of a device's layers:
    /// "Sound: Flat", or "Correction: AutoEq · Sound: Flat".
    public static func layersSummary(correction: Correction?, soundName: String) -> String {
        guard correction != nil else { return "音效：\(soundName)" }
        return "校正：\(correctionName(correction)) · 音效：\(soundName)"
    }
}
