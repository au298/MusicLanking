//
//  PlayCountSnapshotRecord.swift
//  MusicLanking
//
//  前回 poll 時の playCount を記録するスナップショット。
//  現在の playCount との差分を取ることで「この期間に何回再生されたか」を算出する。

import Foundation
import SwiftData

@Model
final class PlayCountSnapshotRecord {
    /// MPMediaItem.persistentID を文字列化したもの
    var trackID: String
    /// 前回 poll 時点での累計再生回数
    var lastKnownPlayCount: Int
    /// スナップショットを取得した日時
    var snapshotAt: Date

    init(trackID: String, playCount: Int, at date: Date) {
        self.trackID = trackID
        self.lastKnownPlayCount = playCount
        self.snapshotAt = date
    }
}
