//
//  PlayHistoryTracker.swift
//  MusicLanking
//
//  MPMediaItem.playCount の差分を定期取得し、PlayEventRecord として SwiftData に保存する。
//  フォアグラウンド復帰時と BGAppRefreshTask の両タイミングで呼ぶ。
//
//  無効化方法: Constants.Features.backgroundRefreshEnabled = false

import Foundation
import MediaPlayer
import BackgroundTasks

@MainActor
final class PlayHistoryTracker {

    static let backgroundTaskIdentifier = "app.furuta.sena.MusicLanking.refresh"

    private let repository: PlayHistoryRepository

    init(repository: PlayHistoryRepository) {
        self.repository = repository
    }

    // MARK: - Poll

    /// ライブラリ全曲の playCount を前回スナップショットと比較し、差分を PlayEventRecord として保存する
    func poll() async {
        guard Constants.Features.backgroundRefreshEnabled else { return }
        guard MPMediaLibrary.authorizationStatus() == .authorized else { return }

        let songs = MPMediaQuery.songs().items ?? []
        let now = Date.now

        for song in songs {
            let trackID = String(song.persistentID)
            let currentCount = song.playCount
            let lastCount = (try? repository.fetchSnapshot(trackID: trackID))?.lastKnownPlayCount ?? 0
            let delta = currentCount - lastCount

            if delta > 0 {
                let event = PlayEventRecord(
                    trackID: trackID,
                    trackTitle: song.title ?? "Unknown",
                    artistName: song.artist ?? "Unknown Artist",
                    albumName: song.albumTitle ?? "",
                    recordedAt: now,
                    playCountDelta: delta
                )
                try? repository.savePlayEvent(event)
            }

            // 差分の有無に関わらずスナップショットは常に更新
            try? repository.upsertSnapshot(trackID: trackID, playCount: currentCount, at: now)
        }
    }

    // MARK: - Background Task

    /// BGAppRefreshTask を次回実行としてスケジュールする（アプリ起動時 / BGTask 完了後に呼ぶ）
    func scheduleBackgroundRefresh() {
        guard Constants.Features.backgroundRefreshEnabled else { return }

        let request = BGAppRefreshTaskRequest(identifier: Self.backgroundTaskIdentifier)
        // 最短15分後以降に実行（iOS が実際のタイミングを決定する）
        request.earliestBeginDate = Date(timeIntervalSinceNow: 15 * 60)
        try? BGTaskScheduler.shared.submit(request)
    }

    // MARK: - BGTask Handler

    /// MusicLankingApp で BGTaskScheduler.shared.register に渡すハンドラ
    func handleBackgroundRefresh(task: BGAppRefreshTask) {
        // 次回をスケジュールしてから実行（タスクがキャンセルされても次回は動く）
        scheduleBackgroundRefresh()

        let pollTask = Task {
            await poll()
            task.setTaskCompleted(success: true)
        }

        task.expirationHandler = {
            pollTask.cancel()
            task.setTaskCompleted(success: false)
        }
    }
}
