//
//  AnalyticsViewModel.swift
//  MusicLanking
//

import Foundation
import Observation

@Observable
@MainActor
final class AnalyticsViewModel {

    var selectedPeriod: RankingPeriod = .monthly
    var topTracks: [Track] = []
    var topArtists: [Artist] = []
    var isLoading: Bool = false
    var errorMessage: String? = nil
    var playCounts: [String: Int] = [:]

    private let musicService: any MusicServiceProtocol
    private let repository: PlayHistoryRepository?

    init(musicService: any MusicServiceProtocol, repository: PlayHistoryRepository? = nil) {
        self.musicService = musicService
        self.repository = repository
    }

    func loadAnalytics() async {
        isLoading = true
        errorMessage = nil
        do {
            if Constants.Features.backgroundRefreshEnabled, let repo = repository {
                try await loadFromPlayEvents(repo: repo)
            } else {
                try await loadFromLibrary()
            }
        } catch {
            errorMessage = "分析データの取得に失敗しました"
        }
        isLoading = false
    }

    // MARK: - Private

    private func loadFromPlayEvents(repo: PlayHistoryRepository) async throws {
        let startDate = Date.startDate(for: selectedPeriod)

        let trackEvents = try repo.fetchTopTrackEvents(from: startDate, limit: Constants.Ranking.defaultTrackLimit)
        topTracks = trackEvents.map {
            Track(id: $0.trackID, title: $0.trackTitle, artistName: $0.artistName,
                  albumName: $0.albumName, durationSeconds: 0, artworkURL: nil)
        }

        let artistResults = try repo.fetchTopArtists(from: startDate, limit: Constants.Ranking.defaultArtistLimit)
        topArtists = artistResults.map {
            Artist(id: $0.name, name: $0.name, imageURL: nil, genres: [])
        }
    }

    private func loadFromLibrary() async throws {
        async let tracks = musicService.fetchTopTracks(for: selectedPeriod, limit: Constants.Ranking.defaultTrackLimit)
        async let artists = musicService.fetchTopArtists(for: selectedPeriod, limit: Constants.Ranking.defaultArtistLimit)
        (topTracks, topArtists) = try await (tracks, artists)
    }
}
