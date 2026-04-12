//
//  ContentView.swift
//  MusicLanking
//
//  Created by 古田聖直 on 2026/04/09.
//

import SwiftUI
import SwiftData

struct ContentView: View {

    private let musicService: any MusicServiceProtocol = AppleMusicService()
    @State private var authService = AuthService()

    let tracker: PlayHistoryTracker
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            HomeView(musicService: musicService)
                .tabItem { Label("ホーム", systemImage: "house") }

            RankingView(musicService: musicService, modelContext: modelContext)
                .tabItem { Label("ランキング", systemImage: "chart.bar") }

            AnalyticsView(musicService: musicService, modelContext: modelContext)
                .tabItem { Label("分析", systemImage: "waveform.path.ecg") }

            ProfileView(authService: authService)
                .tabItem { Label("プロフィール", systemImage: "person") }
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            // フォアグラウンド復帰のたびに poll + 次回 BGTask をスケジュール
            Task {
                await tracker.poll()
                tracker.scheduleBackgroundRefresh()
            }
        }
    }
}

#Preview {
    ContentView(tracker: PlayHistoryTracker(
        repository: PlayHistoryRepository(context: AppDatabase.shared.container.mainContext)
    ))
    .modelContainer(AppDatabase.shared.container)
}
