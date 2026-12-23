#!/usr/bin/perl
# 结果图（第 6 层）的统计表：图型、用途、绘图工具、样式做法、图例位置、字体、配色。
# 第 6 层的 notes.md 里用 {{stats:名字}} 引用这里生成的表，数字不手写。
#
# 用法: perl tools/chart_stats.pl          （在 perl tools/build.pl 之前运行；build.pl 也会自动调用它）
# 输入:
#   catalog/result_figures.tsv   51 篇论文里的全部结果图（逐张人工归类：图型、用途）
#   catalog/charts.txt           已收录结果图的样式标签
#   catalog/paper_figures.tsv    每篇论文一共多少张图（tools/inventory_figs.pl 生成）
#   catalog/figures_meta.tsv     每张已收录图的绘图工具、字体（tools/fig_meta.pl --catalog 生成）
#   catalog/figures.txt、catalog/palettes.tsv（上一次 build.pl 的结果，没有就跳过配色表）
# 输出: catalog/stats/*.md
use strict;
use warnings;
use utf8;
use File::Basename;
use File::Path 'make_path';
use Cwd 'abs_path';

binmode(STDOUT, ':encoding(UTF-8)'); binmode(STDERR, ':encoding(UTF-8)');
my $root = abs_path(dirname($0) . "/..");
my $out  = "$root/catalog/stats"; make_path($out);

sub tsv {    # 带表头的 TSV -> 行的列表（每行一个哈希）；# 开头的行是注释
    my $f = shift; my @r;
    open my $h, '<:encoding(UTF-8)', $f or return ();
    my @col;
    while (<$h>) {
        chomp; s/\r$//; next if /^\s*(#|$)/;
        my @v = split /\t/, $_, -1;
        if (!@col) { @col = @v; next }
        my %x; @x{@col} = @v; push @r, \%x;
    }
    close $h; @r
}
sub rows {
    my $f = shift; my @r;
    open my $h, '<:encoding(UTF-8)', $f or return ();
    while (<$h>) { chomp; s/\r$//; next if /^\s*(#|$)/; push @r, [ map { s/^\s+|\s+$//gr } split /\|/, $_, -1 ]; }
    close $h; @r
}
sub list { grep { length } map { s/^\s+|\s+$//gr } split /[,，]/, shift // '' }
sub pct  { my ($a, $b) = @_; $b ? sprintf('%d%%', 100 * $a / $b + 0.5) : '—' }
sub save { my ($name, $text) = @_; open my $o, '>:encoding(UTF-8)', "$out/$name.md" or die $!; print $o $text; close $o; }
sub median { my @s = sort { $a <=> $b } @_; @s ? (@s % 2 ? $s[ $#s / 2 ] : ($s[ @s / 2 - 1 ] + $s[ @s / 2 ]) / 2) : 0 }

my @res   = tsv("$root/catalog/result_figures.tsv") or die "缺 catalog/result_figures.tsv\n";
my @paper = tsv("$root/catalog/paper_figures.tsv");
my @fmeta = tsv("$root/catalog/figures_meta.tsv");
my %chart = map { $_->[0] => { type => [ list($_->[1]) ], use => [ list($_->[2]) ], style => [ list($_->[3]) ] } } rows("$root/catalog/charts.txt");
my (%zh, %tier);
for my $f (rows("$root/catalog/figures.txt")) { $zh{ $f->[1] } = $f->[5]; $tier{ $f->[1] } = $f->[0]; }
my %fm = map { $_->{slug} => $_ } grep { ($_->{slug} // '') ne '' } @fmeta;
sub short { my $t = shift // ''; $t =~ s/（.*?）\s*$//; $t }    # 例图的链接文字：标题去掉末尾括号里的说明
sub ex_links {    # 几张例图的链接
    my ($max, @slug) = @_; my (@o, %seen);
    for my $s (@slug) { next if $seen{$s}++ || !defined $zh{$s}; push @o, "[" . short($zh{$s}) . "](svg/$s.svg)"; last if @o >= $max; }
    return join('、', @o) || '—';
}

# ---------- 按“图”（论文里一个图号）归并：一张图可以由几个图文件组成 ----------
my (%fig, @forder);
for my $r (@res) {
    my $k = "$r->{key}\t$r->{fig}";
    push @forder, $k unless $fig{$k};
    my $f = $fig{$k} //= { key => $r->{key}, fig => $r->{fig}, type => {}, use => {}, slug => [], src => {}, layout => $r->{layout}, first => undef };
    my @t = list($r->{chart});
    $f->{first} //= $t[0];
    $f->{type}{$_} = 1 for @t;
    $f->{use}{$_} = 1 for list($r->{use});
    $f->{src}{ $r->{source} }++;
    push @{ $f->{slug} }, $r->{slug} if $r->{slug} ne '';
}
my @figs  = map { $fig{$_} } @forder;
my $NFIG  = @figs;
my $NFILE = @res;
my $NCOLL = grep { $_->{slug} ne '' } @res;
my %papers_with = map { $_->{key} => 1 } @figs;

# ---------- 总览 ----------
{
    my ($tot_fig, $tot_file) = (0, 0); my (%pf, @share, @cnt);
    for my $p (@paper) { $tot_fig += $p->{figures}; $tot_file += $p->{files}; $pf{ $p->{key} } = $p->{figures}; }
    my %per; $per{ $_->{key} }++ for @figs;
    for my $p (@paper) { my $n = $per{ $p->{key} } // 0; push @cnt, $n; push @share, $p->{figures} ? $n / $p->{figures} : 0; }
    my %src; $src{ $_->{source} }++ for @res;
    my $phys = grep { $_->{type}{'版图与照片'} } @figs;
    my $wide = grep { $_->{layout} eq '通栏' } @figs;
    my @c = sort { $a <=> $b } @cnt;
    my $t = "| 项目 | 数量 |\n|---|---|\n";
    $t .= sprintf "| 论文 | %d 篇 |\n", scalar @paper if @paper;
    $t .= sprintf "| 这些论文里的图（按图号数） | %d 张 |\n", $tot_fig if $tot_fig;
    $t .= sprintf "| 其中结果图 | **%d 张**（%s） |\n", $NFIG, pct($NFIG, $tot_fig) if $tot_fig;
    $t .= sprintf "| 每篇论文的结果图 | 最少 %d 张，中位数 %s 张，最多 %d 张 |\n", $c[0], median(@c), $c[-1] if @c;
    $t .= sprintf "| 结果图里的物理实现类（版图、布局截图、芯片照片） | %d 张 |\n", $phys;
    $t .= sprintf "| 结果图里通栏排版的 | %d 张（%s） |\n", $wide, pct($wide, $NFIG);
    $t .= sprintf "| 结果图的图文件 | %d 个：矢量文件 %d，直接写在 LaTeX 源码里（pgfplots）%d，位图 %d |\n", $NFILE, $src{'矢量文件'} // 0, $src{'源码内绘制'} // 0, $src{'位图'} // 0;
    $t .= sprintf "| 收进本层的 | **%d 张** |\n", $NCOLL;
    save('overview', $t);
}

# ---------- 图型 ----------
my @TYPE_ORDER;
{
    my (%n, %coll, %ex);
    for my $f (@figs) { for my $t (keys %{ $f->{type} }) { $n{$t}++; } }
    for my $r (@res) { next if $r->{slug} eq ''; my @t = @{ $chart{ $r->{slug} }{type} // [] }; $coll{$_}++ for @t; push @{ $ex{ $t[0] } }, $r->{slug} if @t; }
    for my $r (@res) { next if $r->{slug} eq ''; my @t = @{ $chart{ $r->{slug} }{type} // [] }; shift @t; push @{ $ex{$_} }, $r->{slug} for @t; }    # 主图型优先，其次才是兼有的
    @TYPE_ORDER = sort { $n{$b} <=> $n{$a} || $a cmp $b } keys %n;
    my $t = "| 图型 | 含这种图型的图 | 占结果图的比例 | 本层收录 | 例图 |\n|---|---:|---:|---:|---|\n";
    $t .= sprintf "| %s | %d | %s | %d | %s |\n", $_, $n{$_}, pct($n{$_}, $NFIG), $coll{$_} // 0, ex_links(2, @{ $ex{$_} // [] }) for @TYPE_ORDER;
    save('chart_types', $t);

    # 归并成几个大类，方便正文引用
    my %FAM = ('分组柱状图' => '柱状图一族', '简单柱状图' => '柱状图一族', '堆叠柱状图' => '柱状图一族', '百分比堆叠柱' => '柱状图一族', '三维柱状图' => '柱状图一族', '柱线组合图' => '柱状图一族',
               '折线图' => '折线图', '散点图' => '散点图与 Pareto 图', 'Pareto 前沿图' => '散点图与 Pareto 图', 'Roofline 图' => '散点图与 Pareto 图',
               '箱线图' => '分布类', '小提琴图' => '分布类', '范围与误差线图' => '分布类', '直方图' => '分布类', '累积分布图' => '分布类',
               '热力图' => '二维着色类', '等高线图' => '二维着色类', '点阵图' => '二维着色类',
               '饼图' => '饼图与层次分解', '层次分解图' => '饼图与层次分解', '版图与照片' => '物理实现类', 'Shmoo 图' => '物理实现类');
    my %fn;
    for my $f (@figs) { my %got; $got{ $FAM{$_} // '其他' } = 1 for keys %{ $f->{type} }; $fn{$_}++ for keys %got; }
    my $u = "| 大类 | 包含的图型 | 图数 | 占结果图的比例 |\n|---|---|---:|---:|\n";
    for my $fam (sort { $fn{$b} <=> $fn{$a} || $a cmp $b } keys %fn) {
        my @m = grep { ($FAM{$_} // '其他') eq $fam } @TYPE_ORDER;
        $u .= sprintf "| %s | %s | %d | %s |\n", $fam, join('、', @m), $fn{$fam}, pct($fn{$fam}, $NFIG);
    }
    save('chart_families', $u);
}

# ---------- 用途：每种用途下最常用的图型 ----------
{
    my (%n, %by, %ex);
    for my $f (@figs) { for my $u (keys %{ $f->{use} }) { $n{$u}++; $by{$u}{$_}++ for keys %{ $f->{type} }; } }
    for my $r (@res) { next if $r->{slug} eq ''; my @u = @{ $chart{ $r->{slug} }{use} // [] }; push @{ $ex{ $u[0] } }, $r->{slug} if @u; }
    for my $r (@res) { next if $r->{slug} eq ''; my @u = @{ $chart{ $r->{slug} }{use} // [] }; shift @u; push @{ $ex{$_} }, $r->{slug} for @u; }
    my $t = "| 想说明什么 | 图数 | 论文里最常用的图型（括号里是图数） | 例图 |\n|---|---:|---|---|\n";
    for my $u (sort { $n{$b} <=> $n{$a} || $a cmp $b } keys %n) {
        my @top = sort { $by{$u}{$b} <=> $by{$u}{$a} || $a cmp $b } keys %{ $by{$u} };
        @top = @top[0 .. 3] if @top > 4;
        $t .= sprintf "| %s | %d | %s | %s |\n", $u, $n{$u}, join('、', map { "$_（$by{$u}{$_}）" } @top), ex_links(2, @{ $ex{$u} // [] });
    }
    save('uses', $t);
}

# ---------- 绘图工具：结果图 vs 前五层的结构图 ----------
{
    my (%r, %s, $nr, $ns);
    for my $x (@res) { my $tool = $x->{source} eq '位图' ? '位图（来源不明）' : ($x->{tool} || '未记录'); $r{$tool}++; $nr++; }
    for my $m (@fmeta) { next unless ($tier{ $m->{slug} } // 0) =~ /^[1-5]$/; $s{ $m->{tool} || '未记录' }++; $ns++; }
    my %all = (%r, %s);
    my $t = "| 导出图文件的软件 | 结果图的图文件（共 $nr 个） | 结构图（前五层，共 $ns 张） |\n|---|---:|---:|\n";
    for my $k (sort { ($r{$b} // 0) <=> ($r{$a} // 0) || ($s{$b} // 0) <=> ($s{$a} // 0) || $a cmp $b } keys %all) {
        $t .= sprintf "| %s | %s | %s |\n", $k, ($r{$k} ? "$r{$k}（" . pct($r{$k}, $nr) . "）" : '—'), ($s{$k} ? "$s{$k}（" . pct($s{$k}, $ns) . "）" : '—');
    }
    save('tools', $t);
}

# ---------- 样式做法、图例位置（只统计已收录的图，逐张标注过）----------
{
    my (%n, %ex, %leg, %legex);
    my @slug = grep { $chart{$_} && ($tier{$_} // 0) == 6 } map { $_->{slug} } grep { $_->{slug} ne '' } @res;
    my $N = @slug;
    for my $s (@slug) {
        for my $t (@{ $chart{$s}{style} }) {
            if ($t =~ /^图例|^无图例/) { $leg{$t}++; push @{ $legex{$t} }, $s } else { $n{$t}++; push @{ $ex{$t} }, $s }
        }
    }
    my %DESC = (
        '小多图' => '几个面板并排，每个面板一组条件', '标数值' => '在柱顶、点旁或段内直接写数值或倍数', '图内标注' => '图里有文字、箭头或色带说明',
        '不从零起' => '数值轴的起点不是 0', '归一化' => '数值除以基线，基线为 1', '参照线' => '画一条线表示基线、目标或门槛',
        '双重编码' => '同一系列用两种手段区分（颜色 + 纹理 / 标记 / 线型）', '双轴' => '左右两根数值轴', '共用图例' => '几个面板共用一个图例',
        '对数轴' => '数值轴用对数刻度', '两级横轴' => '横轴标签分两级', '同色深浅' => '有顺序的系列用同一色相的深浅', '纹理' => '柱子用斜线、网格等纹理填充',
        '平均值组' => '最后一组是平均值或几何平均', '横向' => '柱子横着画', '误差线' => '用竖线表示波动范围', '范围带' => '用半透明带表示波动范围',
        '灰度' => '全图没有彩色', '轴线染色' => '轴的刻度和标题染成对应系列的颜色', '色条' => '用色条表示第三个量', '断轴' => '轴中间断开',
        '配对色' => '成对的系列用同一色相的深浅两档', '突出重点' => '只给要强调的对象上色，其余用灰色', '截断柱' => '超出上限的柱子截断并另写数值',
        '非线性轴' => '平方根等其他非线性刻度', '局部放大' => '有局部放大的小图',
    );
    my $t = "| 做法 | 是什么 | 用到的图（共 $N 张） | 占比 | 例图 |\n|---|---|---:|---:|---|\n";
    $t .= sprintf "| %s | %s | %d | %s | %s |\n", $_, $DESC{$_} // '', $n{$_}, pct($n{$_}, $N), ex_links(2, @{ $ex{$_} }) for sort { $n{$b} <=> $n{$a} || $a cmp $b } keys %n;
    save('styles', $t);
    my %LNAME = ('图例在上' => '绘图区上方（横排）', '图例在内' => '绘图区里面的空白处', '无图例' => '没有图例（直接标在图形或坐标轴上）', '图例在右' => '绘图区右侧', '图例在下' => '绘图区下方');
    my $l = "| 图例放在哪里 | 图数（共 $N 张） | 占比 | 例图 |\n|---|---:|---:|---|\n";
    $l .= sprintf "| %s | %d | %s | %s |\n", $LNAME{$_} // $_, $leg{$_}, pct($leg{$_}, $N), ex_links(2, @{ $legex{$_} }) for sort { $leg{$b} <=> $leg{$a} || $a cmp $b } keys %leg;
    save('legend', $l);
}

# ---------- 字体（已收录的结果图里，带内嵌字体信息的）----------
{
    my (%fam, %t3tool, $n, $t3);
    sub font_family {
        my $f = shift;
        return 'DejaVu Sans（Matplotlib 默认）' if $f =~ /DejaVu/i;
        return 'Arial / Helvetica 系'            if $f =~ /Arial|Helvetica|Liberation ?Sans|Nimbus ?Sans|ArialMT|TeXGyreHeros|Arimo/i;
        return 'Times 系'                        if $f =~ /Times|Nimbus ?Rom|Liberation ?Serif|STIX|TeXGyreTermes|Tinos/i;
        return 'Computer Modern / Latin Modern 等 LaTeX 字体' if $f =~ /^CM[A-Z]{1,3}\d|CMU|LMRoman|LMSans|LMMath|^LM[A-Z]|Latin ?Modern|^SFRM|^SFBX|MSBM|^CMEX|NimbusMono|ptm|^F\d+$/i;
        return 'Linux Libertine / Biolinum（ACM 模板的正文字体）' if $f =~ /Libertin|Biolinum/i;
        return 'Calibri'                         if $f =~ /Calibri/i;
        return 'Cambria / Cambria Math'          if $f =~ /Cambria/i;
        return '等宽字体'                        if $f =~ /Courier|Consolas|Mono|Menlo/i;
        return undef if $f =~ /^\(Type 3\)$/;
        return '其他';
    }
    for my $m (@fmeta) {
        next unless ($tier{ $m->{slug} } // 0) == 6 && ($m->{fonts} // '') ne '';
        $n++;
        my %got; for my $f (split /;/, $m->{fonts}) { my $k = font_family($f); $got{$k} = 1 if defined $k; }
        $fam{$_}++ for keys %got;
        if ($m->{type3}) { $t3++; $t3tool{ $m->{tool} }++; }
    }
    my $t = "| 字体 | 用到它的图（共 " . ($n // 0) . " 张带内嵌字体信息） |\n|---|---:|\n";
    $t .= sprintf "| %s | %d |\n", $_, $fam{$_} for sort { $fam{$b} <=> $fam{$a} || $a cmp $b } grep { $_ ne '其他' } keys %fam;
    $t .= sprintf "| 其他 | %d |\n", $fam{'其他'} if $fam{'其他'};
    $t .= sprintf "\n内嵌了 **Type 3 字体**的有 %d 张（%s），按导出软件分：%s。\n", $t3 // 0, pct($t3 // 0, $n), join('，', map { "$_ $t3tool{$_}" } sort { $t3tool{$b} <=> $t3tool{$a} || $a cmp $b } keys %t3tool) if $n;
    save('fonts', $t);
}

# ---------- 配色：第 6 层的配色体系与最常见的颜色（取自上一次 build.pl 的 palettes.tsv）----------
{
    my @pal = grep { ($_->{tier} // '') eq '6' } tsv("$root/catalog/palettes.tsv");
    my %raster = map { $_->{slug} => $_->{raster} } tsv("$root/catalog/figures_built.tsv");
    if (@pal) {
        my (%dom, %any, %col, $ncolor, %ncol);
        for my $p (@pal) {
            my @c = split ' ', $p->{chromatic} // '';
            unless (@c) { $dom{ $raster{ $p->{slug} } ? '颜色在内嵌的位图里（提取不到）' : '纯黑白灰' }++; next }
            $ncolor++;
            my %fam; for my $f (split /,\s*/, $p->{families} // '') { $fam{$1} = $2 if $f =~ m{^(.*) (\d+)/\d+$} }
            my ($top) = sort { $fam{$b} <=> $fam{$a} || $a cmp $b } keys %fam;
            $any{$_}++ for keys %fam;
            $dom{ (defined $top && $fam{$top} * 2 >= @c) ? $top : '自己调的颜色 / 未识别' }++;
            $col{$_}++ for @c[0 .. ($#c > 11 ? 11 : $#c)];    # 每张图只取出现次数最多的 12 种：渐变色条会带出几十种只用一次的中间色
            $ncol{ @c <= 2 ? '1–2 种' : @c <= 4 ? '3–4 种' : @c <= 6 ? '5–6 种' : @c <= 10 ? '7–10 种' : '10 种以上' }++;
        }
        my $t = "| 配色体系 | 作为主色板的图（命中一半以上的彩色） | 至少用到其中一种颜色的图 |\n|---|---:|---:|\n";
        $t .= sprintf "| %s | %d | %s |\n", $_, $dom{$_} // 0, $any{$_} // '—' for sort { ($dom{$b} // 0) <=> ($dom{$a} // 0) || ($any{$b} // 0) <=> ($any{$a} // 0) || $a cmp $b } keys %{ { %dom, %any } };
        save('palette_families', $t);
        # 出现在三篇以上论文里的颜色（按论文数排，免得一篇论文自己的配色靠图多排到前面）
        my %NAME = ('#FF0000' => '纯红', '#0000FF' => '纯蓝', '#008000' => 'CSS 的 green', '#FFA500' => 'CSS 的 orange', '#228B22' => 'CSS 的 forestgreen', '#B22222' => 'CSS 的 firebrick', '#F08080' => 'CSS 的 lightcoral',
            '#1F77B4' => 'Matplotlib 默认色 1（蓝）', '#FF7F0E' => 'Matplotlib 默认色 2（橙）', '#2CA02C' => 'Matplotlib 默认色 3（绿）', '#D62728' => 'Matplotlib 默认色 4（红）',
            '#9467BD' => 'Matplotlib 默认色 5（紫）', '#8C564B' => 'Matplotlib 默认色 6（棕）', '#E377C2' => 'Matplotlib 默认色 7（粉）', '#7F7F7F' => 'Matplotlib 默认色 8（灰）',
            '#BCBD22' => 'Matplotlib 默认色 9（橄榄）', '#17BECF' => 'Matplotlib 默认色 10（青）', '#4472C4' => 'Office 主题蓝', '#ED7D31' => 'Office 主题橙', '#FFC000' => 'Office 主题金',
            '#70AD47' => 'Office 主题绿', '#5B9BD5' => 'Office 主题浅蓝', '#00B050' => 'Office 标准绿', '#C00000' => 'Office 标准深红', '#0070C0' => 'Office 标准蓝',
            '#4285F4' => 'Google 蓝', '#EA4335' => 'Google 红', '#0072BD' => 'MATLAB 默认色 1（蓝）', '#D95319' => 'MATLAB 默认色 2（橙）', '#EDB120' => 'MATLAB 默认色 3（黄）');
        my (%pap);
        for my $p (@pal) {
            my @c = split ' ', $p->{chromatic} // ''; next unless @c;
            my ($key) = $p->{slug} =~ /__(\w+)$/;
            $pap{$_}{ $key // $p->{slug} } = 1 for @c[0 .. ($#c > 11 ? 11 : $#c)];
        }
        my @top = grep { keys(%{ $pap{$_} }) >= 3 } sort { keys(%{ $pap{$b} }) <=> keys(%{ $pap{$a} }) || $col{$b} <=> $col{$a} || $a cmp $b } keys %pap;
        my $u = "| 颜色 | 是什么 | 用到它的论文 | 用到它的图 |\n|---|---|---:|---:|\n"
              . join('', map { "| `$_` | " . ($NAME{$_} // '') . " | " . scalar(keys %{ $pap{$_} }) . " | $col{$_} |\n" } @top);
        save('top_colors', $u);
        my $v = "| 一张图里的彩色数 | 图数 |\n|---|---:|\n" . join('', map { "| $_ | " . ($ncol{$_} // 0) . " |\n" } '1–2 种', '3–4 种', '5–6 种', '7–10 种', '10 种以上');
        $v .= "| 没有彩色（纯黑白灰） | " . ($dom{'纯黑白灰'} // 0) . " |\n";
        $v .= "| 颜色在内嵌的位图里（提取不到） | " . ($dom{'颜色在内嵌的位图里（提取不到）'} // 0) . " |\n";
        save('color_counts', $v);
    }
}
printf "chart_stats: %d 张结果图（%d 个图文件，%d 张已收录） -> catalog/stats/\n", $NFIG, $NFILE, $NCOLL;
