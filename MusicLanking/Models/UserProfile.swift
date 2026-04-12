//
//  UserProfile.swift
//  MusicLanking
//

import Foundation

struct UserProfile: Identifiable, Codable {
    let id: String
    let displayName: String
    let avatarURL: URL?
    // TODO: Spotify / Apple Music ログインの区別を追加予定
}
