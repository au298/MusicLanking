# CLAUDE.md — MusicLanking

Claude Code がこのリポジトリを正しく理解し、安全かつ一貫性のあるコード生成・編集を行うための仕様書。

---

## 1. プロジェクト概要

### アプリの目的と価値
MusicLanking は、ユーザーの音楽再生データを分析し、ランキングや統計をビジュアルで提供する iOS アプリ。
「自分が今年一番聴いた曲は？」という問いに、Spotify Wrapped のような体験をオンデマンドで提供することを目指す。

### 想定ユーザー
- 音楽を日常的に聴くスマートフォンユーザー（10〜30代）
- 自分の聴取傾向や音楽の変化を振り返りたいユーザー
- Spotify または Apple Music のアカウント保有者

---

## 2. 技術スタック

| レイヤー | 技術 |
|---|---|
| フロントエンド | SwiftUI（iOS 26.4+、iPhone / iPad 対応） |
| アーキテクチャ | MVVM（Model - ViewModel - View） |
| 非同期処理 | Swift Concurrency（async/await、Actor） |
| 外部 API | Spotify Web API / MusicKit（Apple Music） |
| ローカル永続化 | SwiftData（または CoreData） |
| ネットワーク | URLSession（Alamofire は導入しない方針） |
| 認証 | OAuth 2.0（Spotify） / Sign in with Apple |
| テスト | XCTest、Swift Testing |

---

## 3. ディレクトリ構成

```
MusicLanking/
├── MusicLankingApp.swift          # @main エントリーポイント
├── ContentView.swift              # ルートビュー
│
├── Features/                      # 機能単位でまとめる
│   ├── Home/
│   │   ├── HomeView.swift
│   │   └── HomeViewModel.swift
│   ├── Ranking/
│   │   ├── RankingView.swift
│   │   ├── RankingViewModel.swift
│   │   └── RankingItem.swift      # Model
│   ├── Analytics/
│   │   ├── AnalyticsView.swift
│   │   └── AnalyticsViewModel.swift
│   └── Profile/
│       ├── ProfileView.swift
│       └── ProfileViewModel.swift
│
├── Services/                      # 外部通信・ビジネスロジック
│   ├── SpotifyService.swift       # Spotify API クライアント
│   ├── AppleMusicService.swift    # MusicKit ラッパー
│   └── AuthService.swift         # OAuth 認証管理
│
├── Models/                        # データモデル
│   ├── Track.swift
│   ├── Artist.swift
│   ├── PlayHistory.swift
│   └── UserProfile.swift
│
├── Persistence/                   # ローカルDB
│   ├── AppDatabase.swift
│   └── PlayHistoryRepository.swift
│
├── Common/                        # 共通UI・ユーティリティ
│   ├── Components/
│   │   ├── RankingCardView.swift
│   │   └── ChartView.swift
│   ├── Extensions/
│   │   ├── Date+Formatting.swift
│   │   └── Color+Theme.swift
│   └── Constants.swift
│
└── Assets.xcassets/
```

---

## 4. コーディングルール

### 命名規則
- **型（struct / class / enum）**: UpperCamelCase（例: `PlayHistoryRepository`）
- **変数・関数**: lowerCamelCase（例: `fetchRecentTracks()`）
- **定数**: lowerCamelCase、`static let` で定義（例: `static let maxRankingCount = 50`）
- **プロトコル**: 役割を表す名詞か `-able` / `-ing` suffix（例: `Trackable`, `Fetching`）
- **ViewModel**: View 名 + `ViewModel`（例: `RankingViewModel`）

### 関数設計
- 1関数1責務を徹底する
- 副作用のある処理は `mutating` または `@MainActor` で明示する
- `throws` と `async` は必要な場合のみ付与。不要な非同期化はしない
- 引数が3つ以上になる場合はラベル付き引数を必ず使う

```swift
// Good
func fetchRanking(for period: RankingPeriod, limit: Int) async throws -> [Track]

// Bad
func fetchRanking(_ p: RankingPeriod, _ n: Int) async throws -> [Track]
```

### コメント方針
- **なぜ（Why）** をコメントする。何をしているか（What）はコードで表現する
- 公開 API（`public` / `internal`）には DocComment（`///`）を書く
- 未実装・暫定処理には `// TODO:` または `// FIXME:` を付与する
- 自明なコードにコメントは不要

```swift
/// Spotify API から直近30日間の再生履歴を取得する
func fetchRecentTracks() async throws -> [Track]

// TODO: Apple Music 対応後にここを分岐させる
```

---

## 5. Claude Code 向けガイドライン（最重要）

### 変更スコープ
- **指示されたファイル・機能のみ変更する**。関連するように見えても、指示のないファイルは触らない
- リファクタリング・整形・コメント追加は明示的に依頼された場合のみ行う
- 既存コードのインデント・スタイル・命名規則を変えない

### 不明点の扱い
- 仕様が不明な箇所は推測でコードを書かず、`// TODO: 仕様確認が必要` コメントを残す
- API の仕様（エンドポイント・レスポンス型）が不明な場合は、`// FIXME: Spotify API 仕様に合わせて修正` を明記してプレースホルダーを置く

### セキュリティ
- **APIキー・トークン・クライアントシークレットをコードに直書きしない**
- 認証情報は Keychain または環境変数（`.xcconfig`）経由で管理する
- ユーザーの再生履歴はローカル DB に保存し、外部に送信しない

### コード生成の原則
- 新規ファイルを作る前に、既存ファイルで対応できないか確認する
- `@MainActor` / `actor` / `Sendable` は必要な場所にのみ付与する（過剰な並行性アノテーションをしない）
- SwiftUI の `View` は軽量に保つ。ロジックは ViewModel に分離する
- `force unwrap`（`!`）は使用禁止。`guard let` または `if let` を使う

---

## 6. 開発フロー

### ブランチ戦略

```
main          # リリース済み・安定版
└── develop   # 統合ブランチ（PRの向き先）
    └── feature/ranking-view       # 機能開発
    └── fix/crash-on-launch        # バグ修正
    └── refactor/viewmodel-split   # リファクタリング
```

- `main` への直接プッシュは禁止
- `feature/*` は develop に PR を出す
- hotfix のみ `main` から直接ブランチを切る

### PR ルール
- PR タイトルは日本語 or 英語どちらでも可。**何をしたか**を一行で明記する
- 変更が大きい場合はスクリーンショットまたは動画を添付する
- レビュワーが理解できない変更には必ず説明コメントを入れる

### コミットメッセージ規約

```
<type>: <概要>

feat:     新機能の追加
fix:      バグ修正
refactor: 動作を変えないコード変更
style:    フォーマット・命名変更
test:     テスト追加・修正
docs:     ドキュメント更新
chore:    ビルド設定・依存関係の変更
```

例:
```
feat: 月間ランキング画面を追加
fix: 再生履歴が重複して保存されるバグを修正
```

---

## 7. 今後の拡張

### 追加予定機能
- [ ] Spotify OAuth 認証フロー実装
- [ ] Apple Music（MusicKit）対応
- [ ] 月間・年間ランキング生成ロジック
- [ ] グラフによるデータ可視化（Swift Charts）
- [ ] ウィジェット対応（WidgetKit）
- [ ] ShareSheet でランキングを画像共有
- [ ] iCloud Sync による複数デバイス対応

### スケーラビリティの考慮
- 複数の音楽サービス（Spotify・Apple Music・YouTube Music）に対応するため、`MusicServiceProtocol` を定義してサービスを抽象化する
- データモデルはサービス非依存（`Track`・`Artist`）に統一し、API レスポンスは各 DTO から変換する
- ランキング生成ロジックはドメイン層（`Services/`）に閉じ込め、View に依存しない設計を維持する
