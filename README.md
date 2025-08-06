# わんこログ (Wankolog) - Flutter版

愛犬の健康と活動を記録するFlutterアプリです。

## 概要

わんこログは、犬の健康管理と日常の記録を簡単に行えるモバイルアプリケーションです。React NativeからFlutterに移植されました。

## 主な機能

### 📝 日常記録
- 食事、散歩、トイレ、薬などの活動を記録
- 写真付きでメモを保存
- 簡単ワンタップ記録

### 📊 データ可視化
- 日次・週次のサマリー表示
- カレンダー形式での記録確認
- 活動パターンの分析

### 🐕 ペット管理
- 複数ペットの登録・管理
- 基本情報（犬種、年齢、体重など）の記録
- ペット写真の保存

### 🏥 医療記録
- 病院受診履歴
- ワクチン接種記録
- 投薬スケジュール管理

### 🔔 リマインダー機能
- 食事時間の通知
- 薬の服用リマインダー
- ワクチン接種予定の通知

### 💎 プレミアム機能
- 広告なし
- 無制限ペット登録
- データエクスポート（CSV）
- クラウドバックアップ

## 技術スタック

### フロントエンド
- **Flutter 3.32.8+** - UIフレームワーク
- **Dart 3.0+** - プログラミング言語
- **Material Design 3** - UIデザインシステム

### 状態管理
- **Riverpod 2.6.1** - 状態管理ライブラリ

### ナビゲーション
- **GoRouter 14.8.1** - 宣言的ルーティング

### データ永続化
- **SQLite (sqflite)** - ローカルデータベース
- **SharedPreferences** - 設定データ保存

### その他
- **Table Calendar** - カレンダーUI
- **Google Mobile Ads** - 広告配信
- **In-App Purchase** - アプリ内購入
- **Local Notifications** - プッシュ通知
- **Image Picker** - 写真選択

## プロジェクト構造

```
lib/
├── main.dart                 # アプリエントリーポイント
├── models/                   # データモデル
│   ├── pet.dart
│   ├── daily_record.dart
│   └── medical_record.dart
├── providers/                # Riverpod プロバイダー
│   ├── pet_provider.dart
│   └── daily_record_provider.dart
├── screens/                  # 画面ウィジェット
│   ├── home_screen.dart
│   ├── calendar_screen.dart
│   ├── history_screen.dart
│   ├── pet_profile_screen.dart
│   └── settings_screen.dart
├── components/              # 再利用可能コンポーネント
│   ├── daily_summary_card.dart
│   ├── weekly_summary_card.dart
│   ├── pet_profile_card.dart
│   ├── notification_card.dart
│   └── banner_ad_widget.dart
├── database/               # データベース関連
│   └── database_helper.dart
└── services/              # ビジネスロジック
    └── (future services)
```

## セットアップ

### 必要条件
- Flutter SDK 3.0.0 以上
- Dart SDK 3.0.0 以上
- Android Studio / Xcode（開発環境）

### インストール

1. リポジトリをクローン
```bash
git clone <repository-url>
cd wankolog_flutter
```

2. 依存関係をインストール
```bash
flutter pub get
```

3. アプリを実行
```bash
flutter run
```

### テスト実行
```bash
flutter test
```

### ビルド
```bash
# デバッグビルド
flutter build apk --debug

# リリースビルド
flutter build apk --release
```

## 開発状況

### ✅ 完了
- [x] プロジェクト設定とセットアップ
- [x] 基本的なナビゲーション構造
- [x] データモデルの定義
- [x] データベース設計と実装
- [x] Riverpodによる状態管理
- [x] ホーム画面の実装
- [x] ペット管理機能
- [x] 履歴表示機能
- [x] 設定画面
- [x] カレンダー表示

### 🔄 進行中
- [ ] 画像アップロード機能
- [ ] 通知機能の実装
- [ ] 医療記録機能の詳細実装

### 📋 今後の予定
- [ ] データエクスポート機能
- [ ] クラウド同期機能
- [ ] 多言語対応
- [ ] アクセシビリティ向上
- [ ] パフォーマンス最適化

## ライセンス

このプロジェクトはMITライセンスの下で公開されています。

## 元のReact Native版について

このFlutter版は、React Native（Expo）で開発された「わんこログ」アプリをベースに移植されたものです。元アプリの主要機能を維持しながら、Flutterのメリットを活かしたクロスプラットフォーム対応を実現しています。

### 移植時の主な変更点
- React Native → Flutter框架
- Redux/Context → Riverpod状態管理
- React Navigation → GoRouter
- Expo SQLite → sqflite
- 日本語ローカライゼーション対応維持