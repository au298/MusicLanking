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

    // TODO: Spotify クライアントIDは .xcconfig で管理し、ここに直書きしない
    // enum Spotify {
    //     static let clientID = Bundle.main.object(forInfoDictionaryKey: "SPOTIFY_CLIENT_ID") as? String ?? ""
    //     static let redirectURI = "musiclanking://callback"
    // }
}
