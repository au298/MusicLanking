//
//  AuthService.swift
//  MusicLanking
//
//  Apple Music 認証の管理。
//  MusicAuthorization（MusicKit）と MPMediaLibrary（MediaPlayer）の
//  両方の権限を取得・管理する。

import Foundation
import Observation
import MusicKit
import MediaPlayer

@Observable
@MainActor
final class AuthService {

    private(set) var isLoggedIn: Bool = false
    private(set) var currentUser: UserProfile? = nil
    private(set) var authorizationStatus: AuthorizationStatus = .notDetermined

    enum AuthorizationStatus {
        case notDetermined
        case authorized
        case denied
    }

    // MARK: - Apple Music

    /// MusicKit + MediaPlayer の両方の認証を要求し、完了したらユーザー情報を取得する
    func loginWithAppleMusic() async {
        authorizationStatus = .notDetermined

        // 1. MusicKit 権限リクエスト
        let musicStatus = await MusicAuthorization.request()
        guard musicStatus == .authorized else {
            authorizationStatus = .denied
            return
        }

        // 2. MediaPlayer（再生回数・ライブラリ）権限リクエスト
        let mediaStatus = await withCheckedContinuation { continuation in
            MPMediaLibrary.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }
        guard mediaStatus == .authorized else {
            authorizationStatus = .denied
            return
        }

        // 3. ユーザー情報取得
        await fetchCurrentUser()
        authorizationStatus = .authorized
        isLoggedIn = true
    }

    func logout() {
        isLoggedIn = false
        currentUser = nil
        authorizationStatus = .notDetermined
        // NOTE: MusicKit / MediaPlayer の権限はシステム設定からしか取り消せない。
        //       ここではアプリ内状態のみリセットする。
    }

    // MARK: - Spotify（未実装）
    // TODO: Spotify OAuth 認証フロー実装後にここを追加
    func loginWithSpotify() async {
        // TODO: ASWebAuthenticationSession を使った OAuth フローを実装
    }

    // MARK: - Private

    private func fetchCurrentUser() async {
        // MusicKit の storefront からユーザー地域情報は取得可能だが
        // 個人情報（名前）の取得 API は MusicKit には存在しない。
        // デバイスの表示名をフォールバックとして使用する。
        let deviceName = await UIDevice.current.name
        currentUser = UserProfile(
            id: "apple-music-user",
            displayName: deviceName,
            avatarURL: nil
        )
    }
}
