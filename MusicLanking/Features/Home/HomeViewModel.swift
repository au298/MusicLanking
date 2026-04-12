//
//  HomeViewModel.swift
//  MusicLanking
//

import Foundation
import Observation

@Observable
@MainActor
final class HomeViewModel {

    var recentTracks: [PlayHistory] = []
    var isLoading: Bool = false
    var errorMessage: String? = nil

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
