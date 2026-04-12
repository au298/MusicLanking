//
//  AppleMusicService.swift
//  MusicLanking
//
//  MusicKit を使った Apple Music のクライアント実装
//  TODO: MusicKit の権限リクエスト（MusicAuthorization.request()）を実装する

import Foundation

final class AppleMusicService: MusicServiceProtocol {

    func fetchRecentTracks(limit: Int) async throws -> [PlayHistory] {
        // TODO: MusicKit で再生履歴を取得する実装
        return []
    }

    func fetchTopTracks(for period: RankingPeriod, limit: Int) async throws -> [Track] {
        // TODO: MusicKit でよく聴く曲を取得する実装
        return []
    }

    func fetchTopArtists(for period: RankingPeriod, limit: Int) async throws -> [Artist] {
        // TODO: MusicKit でよく聴くアーティストを取得する実装
        return []
    }
}
