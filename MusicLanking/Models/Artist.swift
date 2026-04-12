//
//  Artist.swift
//  MusicLanking
//

import Foundation

struct Artist: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let imageURL: URL?
    let genres: [String]
}
