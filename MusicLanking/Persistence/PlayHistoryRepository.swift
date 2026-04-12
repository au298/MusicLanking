//
//  PlayHistoryRepository.swift
//  MusicLanking
//
//  再生履歴のローカル保存・取得を担当するリポジトリ

import Foundation
import SwiftData

@MainActor
final class PlayHistoryRepository {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    /// 再生履歴を保存する（重複は playedAt + trackID で判定）
    func save(_ histories: [PlayHistory]) throws {
        for history in histories {
            // 同一曲・同一再生日時の重複を防ぐ
            let trackID = history.track.id
            let playedAt = history.playedAt
            let descriptor = FetchDescriptor<PlayHistoryRecord>(
                predicate: #Predicate { $0.trackID == trackID && $0.playedAt == playedAt }
            )
            let existing = try context.fetch(descriptor)
            guard existing.isEmpty else { continue }

            let record = PlayHistoryRecord(from: history)
            context.insert(record)
        }
        try context.save()
    }

    /// 全再生履歴を新しい順で取得する
    func fetchAll() throws -> [PlayHistoryRecord] {
        var descriptor = FetchDescriptor<PlayHistoryRecord>(
            sortBy: [SortDescriptor(\.playedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 500
        return try context.fetch(descriptor)
    }

    /// 指定期間内の再生履歴を取得する
    func fetch(from startDate: Date, to endDate: Date) throws -> [PlayHistoryRecord] {
        let descriptor = FetchDescriptor<PlayHistoryRecord>(
            predicate: #Predicate { $0.playedAt >= startDate && $0.playedAt <= endDate },
            sortBy: [SortDescriptor(\.playedAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
}
