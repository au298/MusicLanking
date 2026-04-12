//
//  Constants.swift
//  MusicLanking
//

import Foundation

enum Constants {
    enum Ranking {
        static let defaultTrackLimit = 50
        static let defaultArtistLimit = 20
        static let recentTracksLimit = 20
    }

    enum Features {
        /// true: BGAppRefreshTask + PlayEventRecord による期間別カウントを使用
        /// false: lastPlayedDate フィルタによるフォールバック（BGTask 未使用）
        /// 問題発生時はここを false に変えるだけで無効化できる
        static let backgroundRefreshEnabled = true
    }
}
