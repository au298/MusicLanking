//
//  AnalyticsView.swift
//  MusicLanking
//

import SwiftUI
import SwiftData

struct AnalyticsView: View {

    @State private var viewModel: AnalyticsViewModel

    init(musicService: any MusicServiceProtocol, modelContext: ModelContext) {
        let repo = PlayHistoryRepository(context: modelContext)
        _viewModel = State(initialValue: AnalyticsViewModel(musicService: musicService, repository: repo))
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
                        ProgressView("分析中...")
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else if let error = viewModel.errorMessage {
                        ContentUnavailableView(error, systemImage: "exclamationmark.triangle")
                    } else if viewModel.topTracks.isEmpty {
                        ContentUnavailableView("データがありません", systemImage: "waveform.path.ecg")
                    } else {
                        List {
                            Section("よく聴く曲 TOP 5") {
                                ForEach(viewModel.topTracks.prefix(5)) { track in
                                    TrackRowView(track: track, subtitle: track.artistName)
                                }
                            }
                            Section("よく聴くアーティスト TOP 5") {
                                ForEach(viewModel.topArtists.prefix(5)) { artist in
                                    ArtistRowView(artist: artist)
                                }
                            }
                            // TODO: Swift Charts でグラフ表示を追加する
                        }
                    }
                }
            }
            .navigationTitle("分析")
            .task(id: viewModel.selectedPeriod) {
                await viewModel.loadAnalytics()
            }
        }
    }
}
