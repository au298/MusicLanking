//
//  RankingView.swift
//  MusicLanking
//

import SwiftUI

struct RankingView: View {

    @StateObject private var viewModel: RankingViewModel

    init(musicService: any MusicServiceProtocol) {
        _viewModel = StateObject(wrappedValue: RankingViewModel(musicService: musicService))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("期間", selection: $viewModel.selectedPeriod) {
                    ForEach(RankingPeriod.allCases, id: \.self) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                Group {
                    if viewModel.isLoading {
                        ProgressView("読み込み中...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let error = viewModel.errorMessage {
                        ContentUnavailableView(error, systemImage: "exclamationmark.triangle")
                    } else if viewModel.topTracks.isEmpty {
                        ContentUnavailableView("データがありません", systemImage: "chart.bar")
                    } else {
                        List {
                            Section("曲ランキング") {
                                ForEach(Array(viewModel.topTracks.enumerated()), id: \.element.id) { index, track in
                                    TrackRowView(track: track, subtitle: "\(index + 1)位", rank: index + 1)
                                }
                            }
                            Section("アーティストランキング") {
                                ForEach(Array(viewModel.topArtists.enumerated()), id: \.element.id) { index, artist in
                                    ArtistRowView(artist: artist, rank: index + 1)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("ランキング")
            .task(id: viewModel.selectedPeriod) {
                await viewModel.loadRanking()
            }
        }
    }
}
