//
//  MusicLankingApp.swift
//  MusicLanking
//
//  Created by 古田聖直 on 2026/04/09.
//

import SwiftUI
import SwiftData
import BackgroundTasks

@main
struct MusicLankingApp: App {

    private let database = AppDatabase.shared
    private let tracker: PlayHistoryTracker

    init() {
        let context = AppDatabase.shared.container.mainContext
        let repository = PlayHistoryRepository(context: context)
        tracker = PlayHistoryTracker(repository: repository)

        // BGTask ハンドラはアプリ起動直後に登録する必要がある
        if Constants.Features.backgroundRefreshEnabled {
            BGTaskScheduler.shared.register(
                forTaskWithIdentifier: PlayHistoryTracker.backgroundTaskIdentifier,
                using: nil
            ) { [tracker] task in
                guard let refreshTask = task as? BGAppRefreshTask else { return }
                Task { await tracker.handleBackgroundRefresh(task: refreshTask) }
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(tracker: tracker)
                .modelContainer(database.container)
        }
    }
}
