//
//  ProfileViewModel.swift
//  MusicLanking
//

import Foundation

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published private(set) var user: UserProfile? = nil

    private let authService: AuthService

    init(authService: AuthService) {
        self.authService = authService
    }

    var isLoggedIn: Bool { authService.isLoggedIn }

    func loginWithSpotify() async {
        await authService.loginWithSpotify()
        user = authService.currentUser
    }

    func loginWithAppleMusic() async {
        await authService.loginWithAppleMusic()
        user = authService.currentUser
    }

    func logout() {
        authService.logout()
        user = nil
    }
}
