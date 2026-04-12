//
//  RankingViewModel.swift
//  MusicLanking
//

import Foundation
import Observation

@Observable
@MainActor
final class RankingViewModel {

    var selectedPeriod: RankingPeriod = .monthly
    var topTracks: [Track] = []
    var topArtists: [Artist] = []
    var isLoading: Bool = false
    var errorMessage: String? = nil

    private let musicService: any MusicServiceProtocol

    init(musicService: any MusicServiceProtocol) {
        self.musicService = musicService
    }

    func loadRanking() async {
        isLoading = true
        errorMessage = nil
        do {
            async let tracks = musicService.fetchTopTracks(for: selectedPeriod, limit: 50)
            async let artists = musicService.fetchTopArtists(for: selectedPeriod, limit: 20)
            (topTracks, topArtists) = try await (tracks, artists)
        } catch {
            errorMessage = "ランキングの取得に失敗しました"
        }
        isLoading = false
    }
}
