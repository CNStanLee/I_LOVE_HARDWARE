#!/usr/bin/env bash
# 把缓存里的论文原图渲染成 PNG 预览（用于人工挑图/核对），输出到 .cache/preview/。
# 用法: bash tools/preview.sh <arXiv编号> <源文件相对路径> [最长边像素=1000]
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
id="$1"; f="$2"; px="${3:-1000}"
out="$ROOT/.cache/preview"; mkdir -p "$out"
name="${id}__$(basename "${f%.*}" | tr -c 'A-Za-z0-9_.-' '_')"
pdftoppm -png -cropbox -singlefile -scale-to "$px" "$ROOT/.cache/arxiv/$id/src/$f" "$out/$name" 2>/dev/null && echo "$out/$name.png"
