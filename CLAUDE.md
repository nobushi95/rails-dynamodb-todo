# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## プロジェクト概要

Rails 7.2 + DynamoDB で構築されたTodoアプリ。ActiveRecordを除外し(`--skip-active-record`)、`aws-record` gemでDynamoDBをORMとして使用。

## 開発コマンド

### Docker（推奨）
```bash
docker compose build
docker compose up          # http://localhost:3000 でアクセス（テーブル自動作成）
```

Docker内でコマンド実行:
```bash
docker compose exec web bundle exec rake dynamodb:drop_tables
docker compose exec web bundle exec rails console
```

### ローカル開発
```bash
bundle install
export DYNAMODB_ENDPOINT=http://localhost:8000   # DynamoDB Local必須
bundle exec rake dynamodb:create_tables
bundle exec rails server
```

### Rakeタスク (`lib/tasks/dynamodb.rake`)
```bash
bundle exec rake dynamodb:create_tables   # Todosテーブル作成（既存時はスキップ）
bundle exec rake dynamodb:drop_tables     # Todosテーブル削除
```

### テスト
テストスイートは未導入。

## アーキテクチャ

### ActiveRecordなしのRails構成
`config/application.rb` で必要なrailtiのみロード:
- `active_model/railtie` — フォームヘルパー・バリデーション用
- `action_controller/railtie`
- `action_view/railtie`

ActiveRecordは完全に除外されているため、マイグレーションやDB接続設定は存在しない。

### DynamoDBモデル層 (`app/models/todo.rb`)
- `Aws::Record` をincludeしてDynamoDB ORMとして機能
- `id` はUUID（`SecureRandom.uuid`で生成）、パーティションキーのみ（ソートキーなし）
- `created_at` はDynamoDBにネイティブ日時型がないためISO 8601文字列として保存
- `all_todos` はscan後にRuby側でソート（大規模データには非効率だがチュートリアル用途では許容）
- `find_by_id` はDynamoDB query式（`key_condition_expression`）を使用
- バリデーションはモデルではなくコントローラで手動チェック（`title.present?`）

### AWS設定 (`config/initializers/aws.rb`)
- リージョン: `ap-northeast-1`
- エンドポイント: 環境変数 `DYNAMODB_ENDPOINT`（デフォルト `http://localhost:8000`）
- 認証情報: ローカル開発用のダミー値（本番ではIAMロール等が必要）

### ルーティング (`config/routes.rb`)
標準RESTfulリソースに加え、`PATCH /todos/:id/toggle` でcompletedフラグを切り替えるカスタムアクションあり。ルートパスは `todos#index`。

### フロントエンド
Hotwire（Turbo + Stimulus）と importmap-rails を使用。アセットパイプラインは Sprockets。ビューは ERB テンプレート（`app/views/todos/`）とパーシャル `_form.html.erb` で構成。

### Docker構成
- `bin/docker-entrypoint` が起動時に `rake dynamodb:create_tables` を自動実行
- DynamoDB Local は `-inMemory` モードで動作するため、コンテナ再起動でデータは消える
