//
//  PlayHistoryRepository.swift
//  MusicLanking
//
//  再生履歴・再生イベント・スナップショットのローカル保存・取得を担当するリポジトリ

import Foundation
import SwiftData

@MainActor
final class PlayHistoryRepository {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - PlayHistoryRecord（既存）

    func save(_ histories: [PlayHistory]) throws {
        for history in histories {
            let trackID = history.track.id
            let playedAt = history.playedAt
            let descriptor = FetchDescriptor<PlayHistoryRecord>(
                predicate: #Predicate { $0.trackID == trackID && $0.playedAt == playedAt }
            )
            let existing = try context.fetch(descriptor)
            guard existing.isEmpty else { continue }
            context.insert(PlayHistoryRecord(from: history))
        }
        try context.save()
    }

    // MARK: - PlayEventRecord

    func savePlayEvent(_ event: PlayEventRecord) throws {
        context.insert(event)
        try context.save()
    }

    /// 指定期間内の PlayEventRecord をアーティスト名でグループ化し、再生回数合計の降順で返す
    func fetchTopArtists(from startDate: Date, limit: Int) throws -> [(name: String, count: Int)] {
        let descriptor = FetchDescriptor<PlayEventRecord>(
            predicate: #Predicate { $0.recordedAt >= startDate }
        )
        let events = try context.fetch(descriptor)

        var counts: [String: Int] = [:]
        for event in events {
            counts[event.artistName, default: 0] += event.playCountDelta
        }
        return counts
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .map { (name: $0.key, count: $0.value) }
    }

    /// 指定期間内の PlayEventRecord を trackID でグループ化し、再生回数合計の降順で返す
    func fetchTopTrackEvents(from startDate: Date, limit: Int) throws -> [PlayEventRecord] {
        let descriptor = FetchDescriptor<PlayEventRecord>(
            predicate: #Predicate { $0.recordedAt >= startDate }
        )
        let events = try context.fetch(descriptor)

        // trackID ごとに最も新しいイベント + 合計 delta を集約
        var countMap: [String: Int] = [:]
        var latestEvent: [String: PlayEventRecord] = [:]
        for event in events {
            countMap[event.trackID, default: 0] += event.playCountDelta
            if latestEvent[event.trackID] == nil || event.recordedAt > latestEvent[event.trackID]!.recordedAt {
                latestEvent[event.trackID] = event
            }
        }
        return countMap
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .compactMap { latestEvent[$0.key] }
    }

    // MARK: - PlayCountSnapshotRecord

    func fetchSnapshot(trackID: String) throws -> PlayCountSnapshotRecord? {
        let descriptor = FetchDescriptor<PlayCountSnapshotRecord>(
            predicate: #Predicate { $0.trackID == trackID }
        )
        return try context.fetch(descriptor).first
    }

    func upsertSnapshot(trackID: String, playCount: Int, at date: Date) throws {
        if let existing = try fetchSnapshot(trackID: trackID) {
            existing.lastKnownPlayCount = playCount
            existing.snapshotAt = date
        } else {
            context.insert(PlayCountSnapshotRecord(trackID: trackID, playCount: playCount, at: date))
        }
        try context.save()
    }
}
