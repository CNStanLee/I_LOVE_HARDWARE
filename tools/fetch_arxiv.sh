#!/usr/bin/env bash
# 下载并解包 arXiv 论文的 LaTeX 源码（内含作者的原始矢量图）。
# 用法: bash tools/fetch_arxiv.sh <arXiv编号> [<arXiv编号> ...]
# 结果: .cache/arxiv/<编号>/src/   （.cache 不入库）
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UA="figure-study-script/0.1"

for id in "$@"; do
  d="$ROOT/.cache/arxiv/$id"
  if [ -d "$d/src" ] && [ -n "$(ls -A "$d/src" 2>/dev/null)" ]; then
    echo "$id cached"; continue
  fi
  mkdir -p "$d/src"
  if ! curl -sL -A "$UA" -m 600 -o "$d/src.bin" "https://arxiv.org/e-print/$id"; then
    echo "$id DOWNLOAD-FAILED"; sleep 3; continue
  fi
  kind="$(file -b "$d/src.bin")"
  case "$kind" in
    gzip*)
      if tar -tzf "$d/src.bin" >/dev/null 2>&1; then
        tar -xzf "$d/src.bin" -C "$d/src" 2>/dev/null
      else
        gunzip -c "$d/src.bin" > "$d/src/main.tex"     # 单文件投稿
      fi ;;
    *tar*) tar -xf "$d/src.bin" -C "$d/src" 2>/dev/null ;;
    PDF*)  cp "$d/src.bin" "$d/src/paper.pdf"; echo "$id PDF-ONLY (no LaTeX source)" ;;
    *)     echo "$id UNKNOWN-TYPE: $kind" ;;
  esac
  n=$(find "$d/src" -type f | wc -l)
  echo "$id ok: $n files, $(du -sh "$d/src" | cut -f1)"
  sleep 3   # arXiv 礼貌间隔
done
