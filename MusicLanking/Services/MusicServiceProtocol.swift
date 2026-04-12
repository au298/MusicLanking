//
//  MusicServiceProtocol.swift
//  MusicLanking
//
//  複数の音楽サービス（Spotify / Apple Music）を同一インターフェースで扱うためのプロトコル

import Foundation

protocol MusicServiceProtocol {
    /// 最近の再生履歴を取得する
    func fetchRecentTracks(limit: Int) async throws -> [PlayHistory]

    /// 指定期間のランキングを取得する
    func fetchTopTracks(for period: RankingPeriod, limit: Int) async throws -> [Track]

    /// 指定期間のよく聴いたアーティストを取得する
    func fetchTopArtists(for period: RankingPeriod, limit: Int) async throws -> [Artist]
}

enum RankingPeriod: String, CaseIterable {
    case weekly  = "週間"
    case monthly = "月間"
    case yearly  = "年間"
}
