//
//  SpotifyService.swift
//  MusicLanking
//
//  Spotify Web API のクライアント実装
//  TODO: Spotify OAuth 2.0 認証フロー実装後に各メソッドを実装する

import Foundation

final class SpotifyService: MusicServiceProtocol {

    // FIXME: アクセストークンは Keychain 経由で管理すること。ここに直書きしない
    private var accessToken: String = ""

    func fetchRecentTracks(limit: Int) async throws -> [PlayHistory] {
        // TODO: GET https://api.spotify.com/v1/me/player/recently-played を実装
        return []
    }

    func fetchTopTracks(for period: RankingPeriod, limit: Int) async throws -> [Track] {
        // TODO: GET https://api.spotify.com/v1/me/top/tracks を実装
        return []
    }

    func fetchTopArtists(for period: RankingPeriod, limit: Int) async throws -> [Artist] {
        // TODO: GET https://api.spotify.com/v1/me/top/artists を実装
        return []
    }
}
