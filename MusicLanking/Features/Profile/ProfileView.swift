//
//  ProfileView.swift
//  MusicLanking
//

import SwiftUI

struct ProfileView: View {

    @StateObject private var viewModel: ProfileViewModel

    init(authService: AuthService) {
        _viewModel = StateObject(wrappedValue: ProfileViewModel(authService: authService))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoggedIn, let user = viewModel.user {
                    loggedInView(user: user)
                } else {
                    loginView
                }
            }
            .navigationTitle("プロフィール")
        }
    }

    private var loginView: some View {
        VStack(spacing: 24) {
            Image(systemName: "person.circle")
                .font(.system(size: 80))
                .foregroundStyle(.secondary)

            Text("音楽サービスにログインして\nランキングを始めましょう")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button("Spotify でログイン") {
                Task { await viewModel.loginWithSpotify() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)

            Button("Apple Music でログイン") {
                Task { await viewModel.loginWithAppleMusic() }
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
        }
        .padding()
    }

    private func loggedInView(user: UserProfile) -> some View {
        List {
            Section {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text(user.displayName)
                        .font(.title2.bold())
                }
                .padding(.vertical, 8)
            }

            Section {
                Button("ログアウト", role: .destructive) {
                    viewModel.logout()
                }
            }
        }
    }
}
