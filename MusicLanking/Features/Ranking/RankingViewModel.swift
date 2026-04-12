//
//  RankingViewModel.swift
//  MusicLanking
//

import Foundation

@MainActor
final class RankingViewModel: ObservableObject {

    @Published var selectedPeriod: RankingPeriod = .monthly
    @Published private(set) var topTracks: [Track] = []
    @Published private(set) var topArtists: [Artist] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String? = nil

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
