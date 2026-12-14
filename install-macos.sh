#!/usr/bin/env bash
# install-macos.sh
# macOS で Emacs 設定を動かすための外部ツール導入スクリプト。
# 方針: mise で入れられるものは mise、npm系は bun、Python系は uv。
# 2026-11-03 現在、ほぼ全ツール導入済み。残る不足分のみ記載。
set -euo pipefail

echo "== 1. 前提ツール（mise / bun / uv）確認 =="
for cmd in mise bun uv; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf '  %-8s OK  (%s)\n' "$cmd" "$(command -v "$cmd")"
  else
    printf '  %-8s 不足\n' "$cmd"
  fi
done

echo ""
echo "== 2. mise で導入（言語ランタイム。導入済みなら再確認のみ） =="
# go / node は導入済み。必要に応じて `mise use -g <tool>` でバージョン固定。
mise ls 2>/dev/null | sed 's/^/  /'

echo ""
echo "== 3. npm系 → bun で導入 =="
# 導入済み確認済み。再導入したい場合のみ実行。
#   bun add -g oxfmt typescript-language-server @mermaid-js/mermaid-cli textlint
for tool in oxfmt typescript-language-server mmdc textlint; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '  %-26s OK  (%s)\n' "$tool" "$(command -v "$tool")"
  else
    printf '  %-26s 不足 → `bun add -g %s`\n' "$tool" "$tool"
  fi
done

echo ""
echo "== 4. Python系 → uv で導入 =="
# 導入済み確認済み。再導入したい場合のみ実行。
#   uv tool install python-lsp-server
#   uv tool install jedi-language-server
for tool in pylsp jedi-language-server; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf '  %-26s OK  (%s)\n' "$tool" "$(command -v "$tool")"
  else
    printf '  %-26s 不足 → `uv tool install %s`\n' "$tool" "$tool"
  fi
done

echo ""
echo "== 5. F# LSP（fsautocomplete）※ F# を使う場合のみ =="
if command -v dotnet >/dev/null 2>&1; then
  echo "  dotnet あり。fsautocomplete を導入するには:"
  echo "    dotnet tool install -g fsautocomplete"
else
  echo "  dotnet 不足。F# を使う場合のみ以下を実行:"
  echo "    brew install --cask dotnet-sdk"
  echo "    dotnet tool install -g fsautocomplete"
fi

echo ""
echo "== 6. スキップ済み項目 =="
echo "  - mozc_emacs_helper: macOS では不要（日本語入力は AquaSKK 使用）"
echo "  - var/formatters/ (mermaidfmt / md-mermaid.mjs): 今回スキップ（別途 WSL 側から再現）"
echo "  - cfn-lint / cfn_nag: プロジェクト依存（使うプロジェクトでのみ導入）"

echo ""
echo "完了。導入後に Emacs を再起動してください。"
