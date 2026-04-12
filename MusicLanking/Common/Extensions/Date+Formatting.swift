//
//  Date+Formatting.swift
//  MusicLanking
//

import Foundation

extension Date {
    /// "4月" のような月ラベルを返す
    var monthLabel: String {
        formatted(.dateTime.month(.wide))
    }

    /// "2026年" のような年ラベルを返す
    var yearLabel: String {
        formatted(.dateTime.year())
    }

    /// 指定期間の開始日を返す
    static func startDate(for period: RankingPeriod) -> Date {
        let calendar = Calendar.current
        let now = Date.now
        switch period {
        case .weekly:
            return calendar.date(byAdding: .day, value: -7, to: now) ?? now
        case .monthly:
            return calendar.date(byAdding: .month, value: -1, to: now) ?? now
        case .yearly:
            return calendar.date(byAdding: .year, value: -1, to: now) ?? now
        }
    }
}
