//
//  AppleMusicService.swift
//  MusicLanking
//
//  Apple Music の再生データ取得実装。
//  - 再生履歴・再生回数は MediaPlayer (MPMediaItem) で取得（playCount / lastPlayedDate）
//  - アートワーク URL は MusicKit カタログ検索で補完
//  - MusicKit は認証に使用（MusicAuthorization.request()）

import Foundation
import MusicKit
import MediaPlayer

final class AppleMusicService: MusicServiceProtocol {

    // MARK: - MusicServiceProtocol

    /// ライブラリ内の楽曲を最終再生日時の降順で返す
    func fetchRecentTracks(limit: Int) async throws -> [PlayHistory] {
        try await ensureAuthorized()

        let items = MPMediaQuery.songs().items ?? []
        let recent = items
            .filter { $0.lastPlayedDate != nil }
            .sorted { $0.lastPlayedDate! > $1.lastPlayedDate! }
            .prefix(limit)

        // アートワーク URL を MusicKit で一括補完
        let tracks = await enrich(mediaItems: Array(recent))

        return zip(recent, tracks).map { item, track in
            PlayHistory(track: track, playedAt: item.lastPlayedDate ?? Date())
        }
    }

    /// 指定期間内に再生された楽曲を再生回数（累計）の降順で返す
    /// - Note: MPMediaItem.playCount は累計値のため、期間フィルタは lastPlayedDate で行う。
    ///         「この期間中に1回以上再生した曲」の中から再生回数が多い順に並べる。
    func fetchTopTracks(for period: RankingPeriod, limit: Int) async throws -> [Track] {
        try await ensureAuthorized()

        let startDate = Date.startDate(for: period)
        let items = (MPMediaQuery.songs().items ?? [])
            .filter {
                guard let lastPlayed = $0.lastPlayedDate else { return false }
                return lastPlayed >= startDate && $0.playCount > 0
            }
            .sorted { $0.playCount > $1.playCount }
            .prefix(limit)

        return await enrich(mediaItems: Array(items))
    }

    /// 指定期間内に再生されたアーティストを再生回数合計の降順で返す
    func fetchTopArtists(for period: RankingPeriod, limit: Int) async throws -> [Artist] {
        try await ensureAuthorized()

        let startDate = Date.startDate(for: period)
        let items = (MPMediaQuery.songs().items ?? [])
            .filter {
                guard let lastPlayed = $0.lastPlayedDate else { return false }
                return lastPlayed >= startDate
            }

        // アーティスト名をキーに再生回数を合計
        var playCounts: [String: Int] = [:]
        for item in items {
            let name = item.artist ?? "Unknown Artist"
            playCounts[name, default: 0] += item.playCount
        }

        let sortedNames = playCounts
            .sorted { $0.value > $1.value }
            .prefix(limit)
            .map { $0.key }

        // MusicKit でアートワーク URL を取得
        return await enrichArtists(names: sortedNames)
    }

    // MARK: - Authorization

    /// MusicKit + MediaPlayer の両方の権限を確認・要求する
    private func ensureAuthorized() async throws {
        // MusicKit 認証
        let musicStatus = await MusicAuthorization.request()
        guard musicStatus == .authorized else {
            throw AppleMusicError.notAuthorized
        }

        // MediaPlayer 認証（再生回数・ライブラリアクセスに必要）
        let mediaStatus = await withCheckedContinuation { continuation in
            MPMediaLibrary.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        guard mediaStatus == .authorized else {
            throw AppleMusicError.notAuthorized
        }
    }

    // MARK: - MusicKit Enrichment

    /// MPMediaItem の配列に対して MusicKit カタログ検索でアートワーク URL を補完する
    private func enrich(mediaItems: [MPMediaItem]) async -> [Track] {
        await withTaskGroup(of: Track.self) { group in
            for item in mediaItems {
                group.addTask {
                    let artworkURL = await Self.fetchArtworkURL(
                        title: item.title ?? "",
                        artist: item.artist ?? ""
                    )
                    return Track(
                        id: String(item.persistentID),
                        title: item.title ?? "Unknown",
                        artistName: item.artist ?? "Unknown Artist",
                        albumName: item.albumTitle ?? "",
                        durationSeconds: Int(item.playbackDuration),
                        artworkURL: artworkURL
                    )
                }
            }
            var results: [Track] = []
            for await track in group {
                results.append(track)
            }
            // TaskGroup は順序を保証しないため元の順序に並び直す
            return mediaItems.compactMap { item in
                results.first { $0.id == String(item.persistentID) }
            }
        }
    }

    /// アーティスト名リストに対して MusicKit でアートワーク URL を補完する
    private func enrichArtists(names: [String]) async -> [Artist] {
        await withTaskGroup(of: Artist.self) { group in
            for name in names {
                group.addTask {
                    let imageURL = await Self.fetchArtistImageURL(name: name)
                    return Artist(id: name, name: name, imageURL: imageURL, genres: [])
                }
            }
            var results: [Artist] = []
            for await artist in group {
                results.append(artist)
            }
            return names.compactMap { name in
                results.first { $0.name == name }
            }
        }
    }

    /// MusicKit カタログで曲を検索してアートワーク URL を返す
    private static func fetchArtworkURL(title: String, artist: String) async -> URL? {
        var request = MusicCatalogSearchRequest(term: "\(title) \(artist)", types: [Song.self])
        request.limit = 1
        guard let response = try? await request.response(),
              let song = response.songs.first else { return nil }
        return song.artwork?.url(width: 300, height: 300)
    }

    /// MusicKit カタログでアーティストを検索してイメージ URL を返す
    private static func fetchArtistImageURL(name: String) async -> URL? {
        var request = MusicCatalogSearchRequest(term: name, types: [MusicKit.Artist.self])
        request.limit = 1
        guard let response = try? await request.response(),
              let artist = response.artists.first else { return nil }
        return artist.artwork?.url(width: 300, height: 300)
    }
}

// MARK: - Errors

enum AppleMusicError: LocalizedError {
    case notAuthorized

    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Apple Music またはメディアライブラリへのアクセスが許可されていません"
        }
    }
}
