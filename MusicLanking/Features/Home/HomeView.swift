//
//  HomeView.swift
//  MusicLanking
//

import SwiftUI

struct HomeView: View {

    @State private var viewModel: HomeViewModel

    init(musicService: any MusicServiceProtocol) {
        _viewModel = State(initialValue: HomeViewModel(musicService: musicService))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView("読み込み中...")
                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView(error, systemImage: "exclamationmark.triangle")
                } else if viewModel.recentTracks.isEmpty {
                    ContentUnavailableView("再生履歴がありません", systemImage: "music.note")
                } else {
                    List(viewModel.recentTracks) { history in
                        TrackRowView(
                            track: history.track,
                            subtitle: history.playedAt.formatted(date: .abbreviated, time: .shortened)
                        )
                    }
                }
            }
            .navigationTitle("最近の再生")
            .task {
                await viewModel.loadRecentTracks()
            }
        }
    }
}
