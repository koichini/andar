# andar - プロジェクトガイド

強度を使った platformer(Godot 4.6.2 / GDScript)。
リポジトリ共通ルールは `godot-lab/CLAUDE.md` に準拠する。

## 開発ノート(zettelkasten)

設計メモ・実装ログ・次タスクは別リポジトリの zettelkasten で管理している。
コード(このリポジトリ)とノート(zettelkasten)の 2 か所で 1 プロジェクトを構成する。

- 場所: `~/zettelkasten/DEV/game/andar/`。課題の管理は work-notes skill に従う
  - `README.md` … 起点。課題の状態を `## DOING`(優先度順) / `## PENDING` で持つ
  - `issue/NN/README.md` … 課題ノート。サブタスクの状態は `### DOING` / `### PENDING` / `### ARCHIVE` で持つ
  - `issue/ARCHIVE.md` … 閉じた課題の一覧。普段は読まない
- 進捗確認・次タスク提案は、work-notes skill の「作業の再開」で出す
  - `README.md` の `## DOING` の先頭の課題ノート → その `### DOING` の先頭のサブタスクが次にやるもの
  - コードと食い違う場合は断定せずユーザーに確認する
- ノートの編集はユーザーの依頼があったときのみ行う
  - 書式・リンクの書き方は work-notes skill と `~/zettelkasten/CLAUDE.md` に従う(必要時のみ読む)
  - `## LINK` には `[andar](DEV/game/andar/README.md)` を置く
  - 新規の課題を作ったら、`README.md`(サブタスクなら親の課題ノート)の DOING / PENDING にリンクを足す

## ゲームコンセプト

- 強度(1~3)を選んで横移動・ジャンプするアクション
- ボタン長押し不可。単押しのインパルス移動(音ゲーに近い操作感)
- クリアスピード基準のスコアアタック

## シーン構成とフロー

- `scenes/Main.tscn` … エントリポイント(即 Title へ遷移)
- `scenes/Title.tscn` … タイトル(Start / Quit)
- `scenes/Game.tscn` … ゲーム本体の外枠(Player / HUD / LevelRoot)。`SceneManager.level` のステージを LevelRoot に読み込む
- `scenes/levels/NN.tscn` … ステージの中身(TileMapLayer / Goal / DeathArea / SpawnPoint)。Player・HUD は持たない
- 遷移は SceneManager を通す(フェード付き・二重遷移ガードあり)
  - ゲームの進行は `next_stage()` / `go_title()` / `retry()`、それ以外は `change_scene(path)`
- Goal / DeathArea 到達時は Player の physics を止めてから遷移する
  - Goal → `next_stage()`(最後のステージ `LAST_LEVEL` の後は Title)
  - DeathArea → `retry()`(同じステージをやり直す)
- ステージを足したら `SceneManager.LAST_LEVEL` を増やす

## Autoload(project.godot 登録済み)

- `Constants` … 画面サイズ・カラーパレット(`Constants.COLORS.bg` 形式)
- `SceneManager` … フェード付きシーン遷移と、ゲームの進行(今のステージ番号 `level`。0 はタイトル)を持つ(CanvasLayer、.tscn で登録)
- `GameState` … score 保持。Title の Start 押下時に `reset()` を呼ぶ(`SceneManager.level` も 0 に戻す)

## プレイヤー挙動(scripts/player.gd)

- `ui_left` / `ui_right` の単押しで `impulse_speed` を与え、`friction` で減速
- `ui_accept` で接地時のみジャンプ
- 定数: `JUMP_SPEED` / `GRAVITY`、調整値: `@export` の `impulse_speed` / `friction`

## 描画設定(project.godot)

- viewport 320x240、window 640x480、integer scale、ピクセルスナップ有効
- テクスチャフィルタ: Nearest(ピクセルアート前提)
- レンダラ: GL Compatibility(HTML5 配布のため変更しない)

## 注意点

- `Constants.SCREEN_WIDTH/HEIGHT`(960x720)と project.godot の
  viewport(320x240)が現在不一致。画面サイズを触るときは両方を同期させる
- `addons/audio_manager/` は BGM/SE 再生ユーティリティ(現状未使用、bus "BGM"/"SE" 前提)
- 入力アクションは組み込みの `ui_*` を流用中。独自アクション追加時は
  project.godot の InputMap 定義とセットで行う
