#!/bin/bash
# goal-ci.sh - Fable と /goal で長時間タスクを CI/CD からワンショット起動する
#
# 対応テクニック: T65 Fable で長時間・大規模タスクを自律実行する
#
# 前提:
#   - ANTHROPIC_API_KEY が設定されていること
#   - scripts/verify.sh が「移行チェックの合否」を終了コードで返すこと
#
# ポイント:
#   --bare        : Hooks・Skills・Plugins・MCP・CLAUDE.md の自動読み込みをスキップし、
#                   CI 向けに毎回同じ条件で起動する
#   --output-format json : コストを含む構造化出力を得て、重いモデルのコストを可視化する
#   /goal ...     : 完了条件を1つ渡す。各ターン終了後に評価用モデルが条件を判定し、
#                   満たしていなければ次のターンを自動で開始する
#
# 条件文は「測定可能な終了状態」「どう証明するか」「途中で崩してはいけない制約」の
# 3点を満たすように書く。想定外の長時間実行を防ぐため、ターン上限も条件に含める。

set -euo pipefail

# 最上位クラスのモデル（fable）はデフォルトでは使われないため、
# --model で明示的に指定する。指定を忘れると軽量モデルのままで指示待ちになる。
claude -p --bare \
  --model fable \
  --output-format json \
  "/goal all migration checks in scripts/verify.sh pass, or stop after 20 turns"
