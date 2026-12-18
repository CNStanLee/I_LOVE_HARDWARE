#!/usr/bin/env bash
# 批量取源码并列出"像结构图"的矢量图候选（按图题关键字过滤掉实验结果曲线）。
# 用法: bash tools/triage.sh [--all] <arXiv编号> [...]
#   --all  不过滤，列出全部图
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ALL=0
if [ "${1:-}" = "--all" ]; then ALL=1; shift; fi

for id in "$@"; do
  bash "$ROOT/tools/fetch_arxiv.sh" "$id" >/dev/null 2>&1
  if [ ! -d "$ROOT/.cache/arxiv/$id/src" ]; then echo "# $id: no source"; continue; fi
  perl "$ROOT/tools/list_figs.pl" "$id" 120 2>/dev/null | ALL=$ALL perl -ne '
    if (/^#/) { print; next }
    my ($n, $k, $f, $cap) = split /\t/, $_, 4;
    next unless $ENV{ALL} || $k eq "VEC";
    my $struct = $cap =~ /architect|block diagram|structure|overview|datapath|data path|schematic|circuit|pipeline|microarch|hardware|layout|floorplan|logic|cell|unit|engine|module|tree|network|array|multiplier|adder|LUT|DSP|BRAM|memory|flow|format|example|illustrat|diagram|design|stage|kernel|mapping|operation|scheme|topology/i;
    my $plot   = $cap =~ /speed-?up|accuracy|comparison|compared|results|versus|\bvs\b|breakdown|utili[sz]ation|throughput|latency|distribution|histogram|trade-?off|pareto|runtime|execution time|normali[sz]ed|scalab|power consumption|energy consumption|evaluat|sweep|impact of|effect of|sensitivity|loss curve|error rate|frequency/i;
    next if !$ENV{ALL} && $plot && !($cap =~ /architect|block diagram|schematic|circuit|datapath|microarch/i);
    next if !$ENV{ALL} && !$struct;
    print;
  '
done
