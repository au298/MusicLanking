//
//  AppDatabase.swift
//  MusicLanking
//
//  SwiftData を使ったローカル DB の設定
//  TODO: SwiftData の @Model マクロに移行する際に Track / PlayHistory を @Model に変換する

import Foundation
import SwiftData

@MainActor
final class AppDatabase {

    static let shared = AppDatabase()

    let container: ModelContainer

    private init() {
        let schema = Schema([
            PlayHistoryRecord.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            container = try ModelContainer(for: schema, configurations: config)
        } catch {
            fatalError("SwiftData の初期化に失敗: \(error)")
        }
    }
}

/// SwiftData 用の永続化モデル（ネットワーク取得の Track とは分離する）
@Model
final class PlayHistoryRecord {
    var id: UUID
    var trackID: String
    var trackTitle: String
    var artistName: String
    var albumName: String
    var playedAt: Date

    init(from history: PlayHistory) {
        self.id = history.id
        self.trackID = history.track.id
        self.trackTitle = history.track.title
        self.artistName = history.track.artistName
        self.albumName = history.track.albumName
        self.playedAt = history.playedAt
    }
}
