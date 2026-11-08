# Rails + DynamoDB Todo チュートリアル

Rails 7.2 と Amazon DynamoDB Local を使ったシンプルな Todo アプリです。
Docker Compose で環境を一括管理し、DynamoDB の基本的な CRUD 操作を学べます。

## 技術スタック

- Ruby 3.3.13 / Rails 7.2
- Amazon DynamoDB Local (Docker)
- aws-record / aws-sdk-dynamodb
- Docker + Docker Compose

## セットアップ

### 1. リポジトリをクローン

```bash
cd rails-dynamodb-todo
```

### 2. Docker イメージをビルド

```bash
docker compose build
```

### 3. アプリケーションを起動

```bash
docker compose up
```

起動時に DynamoDB テーブルが自動作成されます。

### 4. ブラウザでアクセス

http://localhost:3000

## 使い方

- **Todo 作成**: 「新規作成」ボタンからタイトルを入力して作成
- **Todo 編集**: 各 Todo の「編集」リンクをクリック
- **完了/未完了の切替**: チェックボックスアイコンをクリック
- **Todo 削除**: 「削除」ボタンをクリック（確認ダイアログあり）

## プロジェクト構成

```
app/
├── models/todo.rb              # aws-record を使った DynamoDB モデル
├── controllers/todos_controller.rb  # CRUD + toggle アクション
└── views/todos/                # ERB テンプレート
config/
├── initializers/aws.rb         # AWS SDK の設定 (DynamoDB Local 向け)
└── routes.rb                   # ルーティング
lib/tasks/dynamodb.rake         # テーブル作成/削除 Rake タスク
```

## Rake タスク

```bash
# テーブル作成
docker compose exec web bundle exec rake dynamodb:create_tables

# テーブル削除
docker compose exec web bundle exec rake dynamodb:drop_tables
```

## Docker を使わないローカル実行

DynamoDB Local を別途起動した状態で:

```bash
export DYNAMODB_ENDPOINT=http://localhost:8000
bundle install
bundle exec rake dynamodb:create_tables
bundle exec rails server
```

## テーブルスキーマ

### Todos テーブル

| 項目 | 値 |
|---|---|
| テーブル名 | `Todos` |
| パーティションキー | `id` (String) |
| ソートキー | なし |
| 課金モード | PAY_PER_REQUEST (オンデマンド) |

#### 属性一覧

| 属性名 | DynamoDB 型 | Ruby 型 | 説明 |
|---|---|---|---|
| `id` | S (String) | `string_attr` | UUID v4。パーティションキー (Hash Key) |
| `title` | S (String) | `string_attr` | Todo のタイトル |
| `completed` | BOOL (Boolean) | `boolean_attr` | 完了フラグ。デフォルト `false` |
| `created_at` | S (String) | `string_attr` | 作成日時 (ISO 8601 形式) |

#### 設計のポイント

- **パーティションキーのみ**のシンプルな設計。ソートキーは使用しない
- `id` に UUID を使用することでキーの分散性を確保し、ホットパーティションを回避
- `created_at` を String (ISO 8601) で保存しているのは、DynamoDB にネイティブな日時型がないため。ソート用途には `scan` 後に Ruby 側でソートしている
- `PAY_PER_REQUEST` (オンデマンドモード) を採用し、プロビジョニング容量の管理を不要にしている。開発・チュートリアル用途に最適

## ポイント解説

### ActiveRecord を使わない理由

DynamoDB は NoSQL データベースのため、ActiveRecord の代わりに `aws-record` gem を使用します。
`rails new` 時に `--skip-active-record` を指定して、ActiveRecord を無効化しています。

### aws-record の基本

```ruby
class Todo
  include Aws::Record
  set_table_name "Todos"
  string_attr :id, hash_key: true
  string_attr :title
  boolean_attr :completed, default_value: false
end
```

- `include Aws::Record` で DynamoDB テーブルと Ruby クラスをマッピング
- `string_attr`, `boolean_attr` などでフィールドを定義
- `hash_key: true` でパーティションキーを指定

### DynamoDB Local

開発・テスト用に AWS 公式が提供するローカル版 DynamoDB です。
Docker で簡単に起動でき、実際の AWS アカウントなしで DynamoDB の機能を試せます。
