//
//  PlayHistory.swift
//  MusicLanking
//

import Foundation

struct PlayHistory: Identifiable, Codable {
    let id: UUID
    let track: Track
    let playedAt: Date

    init(track: Track, playedAt: Date) {
        self.id = UUID()
        self.track = track
        self.playedAt = playedAt
    }
}
