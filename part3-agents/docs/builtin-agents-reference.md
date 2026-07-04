# 組み込み Sub-agent リファレンス

Claude Code に最初から組み込まれている Sub-agent の一覧です。

## 組み込み Sub-agent 一覧

| Sub-agent | モデル | ツール | 用途 |
|-----------|--------|--------|------|
| Explore | 継承 | 読み取り専用 | コードベース探索・検索 |
| Plan | 継承 | 読み取り専用 | Plan モード時のリサーチ |
| General-purpose | 継承 | 全ツール | 複雑な複数ステップタスク |
| Bash | 継承 | Bash のみ | ターミナルコマンドの独立実行 |
| statusline-setup | Sonnet | 読み書き | /statusline 設定時 |
| Claude Code Guide | Haiku | 読み取り | Claude Code 機能の質問応答 |

主要な組み込み Sub-agent は Explore・Plan・general-purpose の 3 つで、いずれも
メイン会話のモデルを継承します。Explore は Claude API 上では Opus が上限で、
メイン会話が Opus 相当なら Explore も Opus、Sonnet や Haiku ならその同じモデルで
動きます。

## Explore Sub-agent の thoroughness レベル

| レベル | 用途 |
|--------|------|
| quick | 特定ファイルの検索、ピンポイントの確認 |
| medium | バランスの取れた探索 |
| very thorough | コードベース全体の網羅的分析 |

Explore はメイン会話のモデルを継承するため、常に低コストのモデルで動くとは
限りません。探索を必ず低コストのモデルに固定したい場合は、`Explore` という名前の
カスタム Sub-agent を作成し、`model: haiku` を指定します。同名のカスタム
Sub-agent は組み込みを上書きし、自身の `model` フィールドを保持します。

## 特定 Sub-agent の無効化

組み込み Sub-agent を使わせたくない場合は、settings.json の permissions.deny に
`Agent(subagent-name)` 形式で指定します。

```json
{
  "permissions": {
    "deny": [
      "Agent(Explore)",
      "Agent(general-purpose)"
    ]
  }
}
```

CLI フラグでも指定できます。

```bash
claude --disallowedTools "Agent(Explore)"
```

> **Note**: v2.1.63 で Task ツールは Agent に改名されました。旧 `Task(...)` 形式は
> エイリアスとして引き続き動作します。

## Sub-agent の管理コマンド

v2.1.198 以降、`/agents` コマンドは作成ウィザードを開きません。実行すると
「Claude に依頼するか `.claude/agents/` を直接編集してください」という案内が
表示されます。Sub-agent ファイルの追加・編集は、ファイルを直接編集するか
Claude に依頼します。

なお `claude agents` は Sub-agent の定義一覧を表示するコマンドではありません。
並列に動くバックグラウンドセッションを監視・起動する agent view を開くコマンドです。

```bash
claude agents
```

## 注意事項

- Explore と Plan は読み取り専用ツールのみが有効（Write と Edit は拒否）
- v2.1.172 以降、Sub-agent は自身の Sub-agent を生成できます（ネスト深さは 5 まで固定で、それより深い階層では Agent ツールが渡されません）
- 特定の Sub-agent にネストを禁止したい場合は、その `tools` から `Agent` を外すか `disallowedTools` に追加する
