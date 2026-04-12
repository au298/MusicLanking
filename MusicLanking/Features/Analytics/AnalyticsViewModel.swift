//
//  AnalyticsViewModel.swift
//  MusicLanking
//

import Foundation

@MainActor
final class AnalyticsViewModel: ObservableObject {

    @Published var selectedPeriod: RankingPeriod = .monthly
    @Published private(set) var topTracks: [Track] = []
    @Published private(set) var topArtists: [Artist] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String? = nil

    // 再生回数のサマリー（曲ID → 再生回数）
    @Published private(set) var playCounts: [String: Int] = [:]

    private let musicService: any MusicServiceProtocol

    init(musicService: any MusicServiceProtocol) {
        self.musicService = musicService
    }

    func loadAnalytics() async {
        isLoading = true
        errorMessage = nil
        do {
            async let tracks = musicService.fetchTopTracks(for: selectedPeriod, limit: 50)
            async let artists = musicService.fetchTopArtists(for: selectedPeriod, limit: 20)
            (topTracks, topArtists) = try await (tracks, artists)
            // TODO: ローカル DB の再生履歴から playCounts を集計する処理を追加
        } catch {
            errorMessage = "分析データの取得に失敗しました"
        }
        isLoading = false
    }
}
