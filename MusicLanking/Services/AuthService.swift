//
//  AuthService.swift
//  MusicLanking
//
//  OAuth 2.0 認証の管理（Spotify）と Sign in with Apple の窓口

import Foundation

@MainActor
final class AuthService: ObservableObject {

    @Published private(set) var isLoggedIn: Bool = false
    @Published private(set) var currentUser: UserProfile? = nil

    // TODO: Spotify OAuth コールバック URI を Info.plist に登録する
    // TODO: クライアントID / シークレットは .xcconfig で管理し、ここに直書きしない

    func loginWithSpotify() async {
        // TODO: ASWebAuthenticationSession を使った OAuth フローを実装
    }

    func loginWithAppleMusic() async {
        // TODO: MusicAuthorization.request() を呼び出す
    }

    func logout() {
        isLoggedIn = false
        currentUser = nil
        // TODO: Keychain からトークンを削除する
    }
}
