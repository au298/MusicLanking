//
//  HomeViewModel.swift
//  MusicLanking
//

import Foundation

@MainActor
final class HomeViewModel: ObservableObject {

    @Published private(set) var recentTracks: [PlayHistory] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String? = nil

    private let musicService: any MusicServiceProtocol

    init(musicService: any MusicServiceProtocol) {
        self.musicService = musicService
    }

    func loadRecentTracks() async {
        isLoading = true
        errorMessage = nil
        do {
            recentTracks = try await musicService.fetchRecentTracks(limit: 20)
        } catch {
            errorMessage = "再生履歴の取得に失敗しました"
        }
        isLoading = false
    }
}
