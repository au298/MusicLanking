//
//  PlayEventRecord.swift
//  MusicLanking
//
//  poll 時に検出した「再生された」イベントの記録。
//  recordedAt は厳密な再生日時ではなく poll したタイミング（≒ 再生日時）。

import Foundation
import SwiftData

@Model
final class PlayEventRecord {
    var trackID: String
    var trackTitle: String
    var artistName: String
    var albumName: String
    /// poll したタイミング（再生日時の近似値）
    var recordedAt: Date
    /// 前回 poll からの再生回数の増分
    var playCountDelta: Int

    init(
        trackID: String,
        trackTitle: String,
        artistName: String,
        albumName: String,
        recordedAt: Date,
        playCountDelta: Int
    ) {
        self.trackID = trackID
        self.trackTitle = trackTitle
        self.artistName = artistName
        self.albumName = albumName
        self.recordedAt = recordedAt
        self.playCountDelta = playCountDelta
    }
}
