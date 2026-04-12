//
//  ContentView.swift
//  MusicLanking
//
//  Created by 古田聖直 on 2026/04/09.
//

import SwiftUI

struct ContentView: View {

    // TODO: DI コンテナを導入する場合はここを差し替える
    private let musicService: any MusicServiceProtocol = SpotifyService()
    @StateObject private var authService = AuthService()

    var body: some View {
        TabView {
            HomeView(musicService: musicService)
                .tabItem {
                    Label("ホーム", systemImage: "house")
                }

            RankingView(musicService: musicService)
                .tabItem {
                    Label("ランキング", systemImage: "chart.bar")
                }

            AnalyticsView(musicService: musicService)
                .tabItem {
                    Label("分析", systemImage: "waveform.path.ecg")
                }

            ProfileView(authService: authService)
                .tabItem {
                    Label("プロフィール", systemImage: "person")
                }
        }
    }
}

#Preview {
    ContentView()
}
