//
//  Track.swift
//  MusicLanking
//

import Foundation

struct Track: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let artistName: String
    let albumName: String
    let durationSeconds: Int
    let artworkURL: URL?
    // TODO: Spotify / Apple Music どちらのソースかを区別するフィールドを追加予定
}
