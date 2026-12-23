#!/usr/bin/perl
# 按清单把论文原始矢量图无损转成 SVG，提取配色，并生成 SOURCES.md。
# 用法: perl tools/build.pl [--only <slug前缀>] [--force]
#   仓库里已经有的 SVG 不会重新转换（不同版本的 pdftocairo 输出不完全相同，重转会让所有文件都出现无意义的改动），
#   只在出处信息有变化时改写文件头注释。要重新转换，用 --only <slug前缀>（只转这些）或 --force（全部重转）。
#
# 输入:
#   catalog/papers.txt       arXiv编号 | 引用键 | 会议/期刊（人工核对）
#   catalog/figures.txt      层 | slug | arXiv编号 | 源文件[#页] | 图号 | 中文标题
#                            源文件写成 @paper.pdf#p=<页>&crop=x,y,w,h 时，从 arXiv 上编译好的论文 PDF 的那一页裁出
#                            （用于直接在 LaTeX 源码里用 pgfplots / TikZ 画、没有单独图文件的图）
#                            图号写 src 表示这个图文件在源码包里、但 arXiv 版正文没有用到
#   catalog/charts.txt       结果图的图型 / 用途 / 样式标签（第 6 层）
#   catalog/figures_meta.tsv tools/fig_meta.pl --catalog 生成：每张图的绘图工具、字体等
#   catalog/papers_meta.tsv  tools/arxiv_meta.pl 生成
#   catalog/licenses.tsv     tools/arxiv_license.pl 生成
#   catalog/parts.txt        零件 id | 来源图 slug | 裁剪框 x,y,w,h | 中文名
# 输出:
#   <层目录>/svg/<slug>.svg            原图（仅格式转换，文件头写明出处与许可）
#   <层目录>/palette/<slug>.svg        该图用到的颜色色卡
#   <层目录>/parts/<id>.svg            零件图：从原图裁出的局部（只改 viewBox）
#   catalog/palettes.tsv               全部配色数据
#   SOURCES.md                         出处与许可总表
#   各层 README.md、PALETTES.md、gallery.html
#
# 只处理 Creative Commons 许可的论文；其他许可的条目会被跳过并报告。
# 论文源码缓存（.cache/arxiv）不在时，沿用仓库里已有的 SVG，只重新生成零件图和文档。
use strict;
use warnings;
use utf8;
use File::Basename;
use File::Path 'make_path';
use File::Copy;
use Cwd 'abs_path';

my $root = abs_path(dirname($0) . "/..");
my ($only, $force) = ('', 0);
while (@ARGV) { my $a = shift; $only = shift if $a eq '--only'; $force = 1 if $a eq '--force'; }

our %TIER = (
    1 => ['1_fpga_components',  '第1层 · FPGA 组件与结构'],
    2 => ['2_asic_components',  '第2层 · ASIC 组件与结构'],
    3 => ['3_fpga_arithmetic',  '第3层 · FPGA 运算结构'],
    4 => ['4_nn_accelerators',  '第4层 · 神经网络加速器结构'],
    5 => ['5_sparse_unrolled',  '第5层 · 稀疏运算引擎与全展开图'],
    6 => ['6_result_figures',   '第6层 · 结果图：实验数据怎么画'],
);
our $RESULT_TIER = 6;    # 这一层是数据图，配色统计与前五层的结构图分开算
sub fig_label {    # 图号的写法；src = 图文件在源码包里，但 arXiv 版正文没有用到
    my ($figno, $zh) = @_;
    return $zh ? '源码包内的图（arXiv 版正文未使用）' : 'not used in the arXiv version of the paper (file from its source package)' if $figno eq 'src';
    return ($zh ? '原图 Fig. ' : 'Fig. ') . $figno;
}

sub rows {
    my $f = shift; my @r;
    open my $h, '<:encoding(UTF-8)', $f or die "$f: $!";
    while (<$h>) { chomp; s/\r$//; next if /^\s*(#|$)/; push @r, [ map { s/^\s+|\s+$//gr } split /\|/ ]; }
    close $h; @r
}
sub tsv {
    my $f = shift; my %m;
    return %m unless -e $f;
    open my $h, '<:encoding(UTF-8)', $f or die "$f: $!";
    while (<$h>) { chomp; s/\r$//; my @f = split /\t/, $_, -1; $m{$f[0]} = \@f; }
    close $h; %m
}

my %paper = map { $_->[0] => { key => $_->[1], venue => $_->[2] } } rows("$root/catalog/papers.txt");
my %meta  = tsv("$root/catalog/papers_meta.tsv");
my %lic   = tsv("$root/catalog/licenses.tsv");
my @figs  = rows("$root/catalog/figures.txt");
# 每张图的中文讲解（catalog/explain.txt：slug | 讲解）
my %explain;
if (open my $eh, "<:encoding(UTF-8)", "$root/catalog/explain.txt") {
    while (<$eh>) { chomp; s/\r$//; next if /^\s*(#|$)/; my ($s, $t) = split /\s*\|\s*/, $_, 2; $explain{$s} = $t if defined $t; }
    close $eh;
}
# 结果图的图型 / 用途 / 样式标签（catalog/charts.txt：slug | 图型 | 用途 | 样式）
my %chart;
if (open my $ch, "<:encoding(UTF-8)", "$root/catalog/charts.txt") {
    while (<$ch>) { chomp; s/\r$//; next if /^\s*(#|$)/; my @c = map { s/^\s+|\s+$//gr } split /\|/, $_, -1; $chart{ $c[0] } = { type => $c[1] // '', use => $c[2] // '', style => $c[3] // '' }; }
    close $ch;
}
# 每张图的绘图工具、字体（catalog/figures_meta.tsv，由 tools/fig_meta.pl --catalog 从原始 PDF 的元数据读出）
my %fmeta;
if (open my $fm, "<:encoding(UTF-8)", "$root/catalog/figures_meta.tsv") {
    chomp(my $head = <$fm> // ''); my @col = split /\t/, $head;
    while (<$fm>) { chomp; s/\r$//; my @v = split /\t/, $_, -1; my %r; @r{@col} = @v; $fmeta{ $r{slug} } = \%r if ($r{slug} // '') ne ''; }
    close $fm;
}
# 已知绘图工具调色板 -> 用于判断每张图的配色体系
my @known = map { [ $_->[0], [ map { [ map { hex } /(..)(..)(..)/ ] } split " ", $_->[1] ] ] } rows("$root/catalog/known_palettes.txt");
# 结果图另外多比对一组数据绘图工具的色板（catalog/known_palettes_plots.txt）
my @known_plot = -e "$root/catalog/known_palettes_plots.txt"
    ? map { [ $_->[0], [ map { [ map { hex } /(..)(..)(..)/ ] } split " ", $_->[1] ] ] } rows("$root/catalog/known_palettes_plots.txt") : ();
sub families {
    my ($plots, @hex) = @_;
    my %hit;
    for my $h (@hex) {
        my @c = map { hex } $h =~ /(..)(..)(..)/;
        for my $k (@known, ($plots ? @known_plot : ())) {
            for my $p (@{ $k->[1] }) {
                if (abs($c[0] - $p->[0]) <= 2 && abs($c[1] - $p->[1]) <= 2 && abs($c[2] - $p->[2]) <= 2) { $hit{ $k->[0] }++; last }
            }
        }
    }
    return %hit;
}

sub lic_name {
    my $u = shift // '';
    return ('CC0 1.0', "https://$u") if $u =~ m{publicdomain/zero};
    if ($u =~ m{creativecommons\.org/licenses/([a-z-]+)/([\d.]+)}) { return ('CC ' . uc($1) . " $2", "https://$u") }
    return (undef, undef);
}
sub authors_short {
    my @a = split /;\s*/, shift // '';
    return @a <= 3 ? join(', ', @a) : "$a[0] et al.";
}
sub hex2 { sprintf '%02X', $_[0] }
sub to_hex {    # "rgb(74.9%, 74.9%, 74.9%)" / "#abc" / "#aabbcc" -> AABBCC
    my $c = shift;
    if ($c =~ /rgb\(\s*([\d.]+)%\s*,\s*([\d.]+)%\s*,\s*([\d.]+)%\s*\)/) { return join '', map { hex2(int($_ * 2.55 + 0.5)) } $1, $2, $3 }
    if ($c =~ /rgb\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*\)/)            { return join '', map { hex2($_) } $1, $2, $3 }
    if ($c =~ /^#([0-9a-f])([0-9a-f])([0-9a-f])$/i)                      { return uc "$1$1$2$2$3$3" }
    if ($c =~ /^#([0-9a-f]{6})$/i)                                       { return uc $1 }
    return undef;
}
sub palette {    # 返回 ([彩色 hex...], [中性色 hex...])，按出现次数降序
    my $svg = shift; my %n;
    while ($svg =~ /(?:fill|stroke|stop-color)\s*[=:]\s*"?\s*(rgb\([^)]*\)|#[0-9a-fA-F]{3,6})/g) {
        my $h = to_hex($1); $n{$h}++ if defined $h;
    }
    my (@chroma, @neutral);
    for my $h (sort { $n{$b} <=> $n{$a} || $a cmp $b } keys %n) {
        my @c = map { hex } $h =~ /(..)(..)(..)/;
        my ($mx, $mn) = (sort { $b <=> $a } @c)[0, 2];
        if ($mx - $mn > 16) { push @chroma, [$h, $n{$h}] } else { push @neutral, [$h, $n{$h}] }
    }
    return (\@chroma, \@neutral);
}
sub swatch_svg {
    my ($chroma, $neutral) = @_;
    my @all = ((map { $_->[0] } @$chroma)[0 .. ($#$chroma > 11 ? 11 : $#$chroma)], (map { $_->[0] } @$neutral)[0 .. ($#$neutral > 3 ? 3 : $#$neutral)]);
    my ($w, $hgt) = (64, 30);
    my $W = $w * (@all || 1);
    my $s = qq{<svg xmlns="http://www.w3.org/2000/svg" width="$W" height="} . ($hgt + 16) . qq{" viewBox="0 0 $W } . ($hgt + 16) . qq{" font-family="Consolas,Menlo,monospace" font-size="10">\n};
    my $x = 0;
    for my $h (@all) {
        $s .= qq{<rect x="$x" y="0" width="$w" height="$hgt" fill="#$h" stroke="#888" stroke-width="0.5"/><text x="} . ($x + $w / 2) . qq{" y="} . ($hgt + 12) . qq{" text-anchor="middle" fill="#444">#$h</text>\n};
        $x += $w;
    }
    return $s . "</svg>\n";
}
sub xml_comment_safe { my $s = shift; $s =~ s/--+/-/g; $s }

my $conv_dir = "$root/.cache/_convert"; make_path($conv_dir);
my (@done, @skipped, @pal); my $nkeep = 0;

for my $f (@figs) {
    my ($tier, $slug, $id, $file, $figno, $zh) = @$f;
    next if $only && index($slug, $only) != 0;
    my $t = $TIER{$tier} or do { push @skipped, "$slug: bad tier '$tier'"; next };
    my $p = $paper{$id}  or do { push @skipped, "$slug: $id not in papers.txt"; next };
    my $m = $meta{$id}   or do { push @skipped, "$slug: $id has no metadata (run tools/arxiv_meta.pl)"; next };
    my ($lname, $lurl) = lic_name($lic{$id} ? $lic{$id}[1] : '');
    unless ($lname) { push @skipped, "$slug: $id is not CC-licensed (" . ($lic{$id} ? $lic{$id}[1] : 'unchecked') . ") -> index only"; next }

    my $page = 1;
    my $crop = '';
    ($file, my $frag) = split /#/, $file, 2;
    if (defined $frag) { $page = $1 if $frag =~ /(?:^|&)p=?(\d+)/; $crop = $1 if $frag =~ /crop=([\d.,]+)/; $page = $frag if $frag =~ /^\d+$/; }
    my $from_paper = $file =~ s/^\@//;    # @paper.pdf：从编译好的论文 PDF 页面上裁
    if ($from_paper && $lname =~ /ND/) { push @skipped, "$slug: $id 是 $lname，不允许演绎，不从论文页面上裁图"; next }
    my $src = $from_paper ? "$root/.cache/arxiv/$id/$file" : "$root/.cache/arxiv/$id/src/$file";
    my $dir = "$root/$t->[0]"; make_path("$dir/svg", "$dir/palette");
    my $out = "$dir/svg/$slug.svg";

    # 文件头注释（出处、许可、做了什么改动）：只依据清单生成，没有源码缓存时也能写出来
    my $cropped = $crop || (defined $frag && $frag =~ /trim=/);
    my $how = $src =~ /\.svg$/i ? 'copied unchanged (already SVG)'
            : $from_paper ? "cropped from page $page of the paper's arXiv PDF (the figure is drawn inside the LaTeX source with pgfplots / TikZ, so the source package has no separate figure file) and converted to SVG with pdftocairo; no other modification"
            : 'converted from the authors\' original ' . ($src =~ /\.e?ps$/i ? 'EPS' : 'PDF') . ' figure to SVG with pdftocairo'
              . ($cropped ? ' (cropped to the area shown in the paper)' : '') . '; no other modification';
    my $au = authors_short($m->[3]);
    my $note = xml_comment_safe(join("\n",
        "  Source : $au, \"$m->[2]\", $p->{venue}.",
        "           arXiv:$id (https://arxiv.org/abs/$id), " . fig_label($figno) . ', ' . ($from_paper ? "page $page of the arXiv PDF" : "file \"$file\"") . '.',
        "  License: $lname ($lurl)",
        "  Changes: $how.",
        "  Collected for study in the I_LOVE_HARDWARE figure library."));
    utf8::encode($note);

    my ($svg, $kept);
    if (-f $out && !$force && !$only) {
        # 仓库里已经有这张图：不重新转换，只在出处信息变了的时候改写文件头注释
        open my $h, '<:raw', $out or die "$out: $!"; $svg = do { local $/; <$h> }; close $h; $kept = 1;
        my ($old) = $svg =~ /<!--\n(.*?)\n-->/s;
        if (!defined $old || $old ne $note) {
            $svg =~ s/<!--\n.*?\n-->/<!--\n$note\n-->/s or $svg =~ s/(<\?xml[^>]*\?>\s*)/$1<!--\n$note\n-->\n/ or $svg = "<!--\n$note\n-->\n$svg";
            open my $o, '>:raw', $out or die "$out: $!"; print $o $svg; close $o; $kept = 2;
        }
    } elsif (!-f $src) {
        unless (-f $out) { push @skipped, "$slug: missing source file $file (run tools/fetch_arxiv.sh" . ($from_paper ? ' --pdf' : '') . " $id)"; next }
        open my $h, '<:raw', $out or die "$out: $!"; $svg = do { local $/; <$h> }; close $h; $kept = 1;
    } else {
    my $tmp = "$conv_dir/$slug.svg";
    unlink $tmp;
    if ($src =~ /\.svg$/i) {
        copy($src, $tmp);
    } else {
        my $pdf = $src;
        if ($src =~ /\.e?ps$/i) {
            $pdf = "$conv_dir/$slug.pdf";
            system('epstopdf', "--outfile=$pdf", $src) == 0 or do { push @skipped, "$slug: epstopdf failed"; next };
        }
        my @cmd = ('pdftocairo', '-svg', '-f', $page, '-l', $page);
        # #trim=l,b,r,t : 复现论文里 \includegraphics[trim=l b r t, clip] 的裁剪（单位 bp，与 LaTeX 相同）
        if (defined $frag && $frag =~ /trim=([\d.,]+)/) {
            my ($l, $b, $r, $tp) = split /,/, $1;
            my ($pw, $ph) = `pdfinfo -f $page -l $page "$pdf"` =~ /Page(?:\s+$page)? size:\s+([\d.]+) x ([\d.]+)/;
            if ($pw) { $crop = join ',', map { int($_ + 0.5) } $l, $tp, $pw - $l - $r, $ph - $tp - $b; }
            else     { push @skipped, "$slug: cannot read page size for trim"; next }
        }
        if ($crop) {
            my ($x, $y, $w, $h) = split /,/, $crop; push @cmd, '-x', $x, '-y', $y, '-W', $w, '-H', $h;
            push @cmd, '-paperw', $w, '-paperh', $h if $from_paper;    # 从整页里裁：把输出页面设成裁剪框那么大，否则图会留在一整页空白中间
        }
        system(@cmd, $pdf, $tmp) == 0 or do { push @skipped, "$slug: pdftocairo failed"; next };
    }
    open my $h, '<:raw', $tmp or do { push @skipped, "$slug: no output"; next };
    $svg = do { local $/; <$h> }; close $h;
    $svg =~ s/(<\?xml[^>]*\?>\s*)/$1<!--\n$note\n-->\n/ or $svg = "<!--\n$note\n-->\n$svg";
    open my $o, '>:raw', $out or die "$out: $!"; print $o $svg; close $o;
    }

    my ($chroma, $neutral) = palette($svg);
    open my $s, '>:raw', "$dir/palette/$slug.svg" or die $!; print $s swatch_svg($chroma, $neutral); close $s;
    my $raster = () = $svg =~ /<image\b/g;
    my %fam = families($tier == $RESULT_TIER, map { $_->[0] } @$chroma);
    my $famstr = join(", ", map { "$_ $fam{$_}/" . scalar(@$chroma) } sort { $fam{$b} <=> $fam{$a} || $a cmp $b } keys %fam);
    push @pal, join("\t", $tier, $slug, $id, join(" ", map { "#$_->[0]" } @$chroma), join(" ", map { "#$_->[0]" } @$neutral), $famstr);
    push @done, { tier => $tier, slug => $slug, id => $id, figno => $figno, zh => $zh, file => $file,
                  kb => int((-s $out) / 1024 + 0.5), raster => $raster, lname => $lname, lurl => $lurl,
                  chroma => scalar(@$chroma), fam => \%fam, famstr => $famstr,
                  hexes => [ map { "#$_->[0]" } @$chroma ], neutrals => [ map { "#$_->[0]" } @$neutral ],
                  exp => $explain{$slug} // "", dims => [ $svg =~ /viewBox="[\d.]+ [\d.]+ ([\d.]+) ([\d.]+)"/ ] };
    printf "%-5s%-56s %5d KB  colors:%2d%s\n", (!$kept ? 'conv' : $kept == 2 ? 'note' : 'keep'), $slug, $done[-1]{kb}, scalar(@$chroma), $raster ? "  [contains $raster embedded bitmap(s)]" : ''
        if !$kept || $kept == 2 || $only;
    $nkeep++ if $kept && $kept == 1;
}
print "SKIP $_\n" for @skipped;
print "$nkeep 张已有的图沿用仓库里的 SVG（未重新转换）\n" if $nkeep;
exit 0 if $only;
my %bySlug = map { $_->{slug} => $_ } @done;

# ---- 零件图：按 catalog/parts.txt 从整图里裁出局部（只改写 viewBox，不重画）----
my (@parts, %part);
for my $r (-e "$root/catalog/parts.txt" ? rows("$root/catalog/parts.txt") : ()) {
    my ($pid, $slug, $box, $zh) = @$r;
    my $d = $bySlug{$slug} or do { print "SKIP part $pid: 找不到来源图 $slug\n"; next };
    if ($d->{lname} =~ /ND/) { print "SKIP part $pid: 来源图 $slug 是 $d->{lname}，不允许演绎，不能裁剪\n"; next }
    my ($x, $y, $w, $h) = split /\s*,\s*/, $box;
    unless (defined $h && $w > 0 && $h > 0) { print "SKIP part $pid: 裁剪框写法应为 x,y,w,h\n"; next }
    my $dir = "$root/$TIER{ $d->{tier} }[0]";
    open my $i, '<:raw', "$dir/svg/$slug.svg" or die "$dir/svg/$slug.svg: $!";
    my $svg = do { local $/; <$i> }; close $i; $svg =~ s/\r\n/\n/g;
    my ($note) = $svg =~ /<!--\n(.*?)\n-->/s;
    $note //= ''; $note =~ s/^  Collected for study.*\n?//m; $note =~ s/\s+\z//;
    my $extra = "  Part   : \"$pid\", a cropped detail of the figure above: x=$x y=$y w=$w h=$h in the units of the converted SVG.\n"
              . "           Only the viewBox was changed; nothing was redrawn, recolored or relabeled."
              . ($d->{lname} =~ /SA/ ? "\n           This cropped version is shared under the same license ($d->{lname})." : '')
              . "\n  Collected for study in the I_LOVE_HARDWARE figure library.";
    $svg =~ s/<!--\n.*?\n-->/<!--\n$note\n$extra\n-->/s or do { print "SKIP part $pid: 来源 SVG 没有出处注释\n"; next };
    $svg =~ s/(<svg\b[^>]*?)\swidth="[^"]*"\s+height="[^"]*"\s+viewBox="[^"]*"/$1 width="$w" height="$h" viewBox="$x $y $w $h"/
        or do { print "SKIP part $pid: 来源 SVG 的根元素不是预期的写法\n"; next };
    make_path("$dir/parts");
    open my $o, '>:raw', "$dir/parts/$pid.svg" or die $!; print $o $svg; close $o;
    my @au = split /;\s*/, $meta{ $d->{id} }[3] // '';    # 简短出处：第一作者的姓 + 会议
    my $cite = (split ' ', $au[0] // '')[-1] . (@au > 1 ? ' et al.' : '') . ", $paper{ $d->{id} }{venue}";
    $part{$pid} = { id => $pid, slug => $slug, box => [$x, $y, $w, $h], zh => $zh, fig => $d, cite => $cite };
    push @parts, $part{$pid};
    printf "part %-16s %-44s %sx%s\n", $pid, $slug, $w, $h;
}
open my $pb, q{>:encoding(UTF-8)}, "$root/catalog/parts_built.tsv" or die $!;
print $pb join("\t", qw(id tier slug x y w h zh cite)), "\n";
print $pb join("\t", $_->{id}, $_->{fig}{tier}, $_->{slug}, @{ $_->{box} }, $_->{zh}, $_->{cite}), "\n" for @parts;
close $pb;

# ---- catalog/palettes.tsv ----
open my $fb, q{>:encoding(UTF-8)}, "$root/catalog/figures_built.tsv" or die $!;
print $fb join("\t", qw(tier slug arxiv figno zh authors title venue license license_url raster width height chromatic neutral explain chart use style tool)), "\n";
for my $d (@done) {
    my $m = $meta{ $d->{id} }; my $p = $paper{ $d->{id} };
    my $c = $chart{ $d->{slug} } // {};
    print $fb join("\t", $d->{tier}, $d->{slug}, $d->{id}, $d->{figno}, $d->{zh}, authors_short($m->[3]), $m->[2], $p->{venue}, $d->{lname}, $d->{lurl},
        $d->{raster}, ($d->{dims}[0] // 0), ($d->{dims}[1] // 0), join(" ", @{ $d->{hexes} }), join(" ", @{ $d->{neutrals} }), $d->{exp},
        $c->{type} // '', $c->{use} // '', $c->{style} // '', ($fmeta{ $d->{slug} } ? $fmeta{ $d->{slug} }{tool} : '')), "\n";
}
close $fb;
open my $po, q{>:encoding(UTF-8)}, "$root/catalog/palettes.tsv" or die $!;
print $po "tier\tslug\tarxiv\tchromatic\tneutral\tfamilies\n"; print $po "$_\n" for @pal; close $po;

# ---- 结果图的统计表（catalog/stats/*.md），第 6 层的 notes.md 用 {{stats:名字}} 引用 ----
system($^X, "$root/tools/chart_stats.pl") == 0 or print "WARN chart_stats.pl 没有跑成功，{{stats:...}} 会留空\n" if -e "$root/catalog/result_figures.tsv";

# ---- SOURCES.md ----
open my $so, '>:encoding(UTF-8)', "$root/SOURCES.md" or die $!;
print $so "# 图片出处与许可（自动生成，勿手改）\n\n";
print $so "由 `tools/build.pl` 根据 `catalog/figures.txt` 生成。每张 SVG 都是论文作者的原图，只做了 PDF→SVG 的格式转换，文件头注释里也写有同样的出处信息。\n\n";
print $so "- **会议/期刊**：取自作者在 arXiv 元数据（comment / journal_ref）里填写的发表信息，个别缺失的已人工核对并在 `catalog/papers.txt` 注明。\n";
print $so "- **原图号**：按 arXiv 版 LaTeX 源码中 figure 环境的出现顺序推得，与正式出版版本可能相差一两位，仅供定位。\n";
print $so "- **许可**：逐篇读取 arXiv 摘要页上的许可声明（`catalog/licenses.tsv`）。带 **ND** 的图只能原样使用，不能改画、不能拆成 Visio 形状；带 **NC** 的不能商用；**SA** 要求衍生作品沿用相同许可。\n";
print $so "- **备注**：“含位图”表示该图内部嵌有栅格图片（常见于 PowerPoint/Visio 导出的阴影、图标或截图），放大后这部分不是矢量。“从论文 PDF 页面裁出”的图是作者用 pgfplots / TikZ 直接画在 LaTeX 源码里的，源码包里没有单独的图文件，所以从 arXiv 上编译好的论文 PDF 的对应页面上按图的范围裁出，同样是矢量。\n\n";
my (%licount, %papers_used);
for my $tier (sort keys %TIER) {
    my @d = grep { $_->{tier} == $tier } @done; next unless @d;
    print $so "## $TIER{$tier}[1]（", scalar(@d), " 张）\n\n| 图 | 内容 | 论文 | 出处 | 原图号 | 许可 | 备注 |\n|---|---|---|---|---|---|---|\n";
    for my $d (@d) {
        my $m = $meta{$d->{id}}; my $p = $paper{$d->{id}};
        $licount{ $d->{lname} }++; $papers_used{ $d->{id} } = 1;
        printf $so "| [%s](%s/svg/%s.svg) | %s | %s, *%s* | %s · [arXiv:%s](https://arxiv.org/abs/%s) | %s | [%s](%s) | %s |\n",
            $d->{slug}, $TIER{$tier}[0], $d->{slug}, $d->{zh}, authors_short($m->[3]), $m->[2], $p->{venue}, $d->{id}, $d->{id},
            ($d->{figno} eq 'src' ? '源码包内，正文未用' : "Fig. $d->{figno}"), $d->{lname}, $d->{lurl},
            join('；', ($d->{raster} ? '含位图' : ()), ($d->{lname} =~ /ND/ ? '禁止改画' : ()), ($d->{file} =~ /^paper\.pdf$/ ? '从论文 PDF 页面裁出' : ()));
    }
    print $so "\n";
}
if (@parts) {
    print $so "## 零件裁剪图（", scalar(@parts), " 张）\n\n";
    print $so "由 `catalog/parts.txt` 定义：从上面的整图里裁出局部（只改写 SVG 的 viewBox，不重画、不改色、不改字），用在第 1 层开头的“先认识零件”一节。只裁允许演绎的许可（CC BY / CC BY-SA / CC0），裁剪图沿用来源图的许可，文件头注释里写有出处和裁剪范围。\n\n";
    print $so "| 零件图 | 内容 | 裁自 | 裁剪框 x,y,w,h | 许可 |\n|---|---|---|---|---|\n";
    for my $p (@parts) {
        my $d = $p->{fig}; my $dir = $TIER{ $d->{tier} }[0];
        printf $so "| [%s](%s/parts/%s.svg) | %s | [%s](%s/svg/%s.svg)（%s，Fig. %s） | %s | [%s](%s) |\n",
            $p->{id}, $dir, $p->{id}, $p->{zh}, $p->{slug}, $dir, $p->{slug}, $p->{cite}, $d->{figno}, join(',', @{ $p->{box} }), $d->{lname}, $d->{lurl};
    }
    print $so "\n";
}
print $so "## 统计\n\n共 ", scalar(@done), " 张图，来自 ", scalar(keys %papers_used), " 篇论文。按许可：",
    join('，', map { "$_ × $licount{$_}" } sort { $licount{$b} <=> $licount{$a} || $a cmp $b } keys %licount), "。\n";
close $so;

# ---- 各层 README.md：由人工撰写的 notes.md 展开 {{fig:slug}} 占位符生成 ----
sub fig_block {
    my ($slug, $w, $used, $tier) = @_;
    my $d = $bySlug{$slug} or return "\n> ⚠️ 找不到图 `$slug`（请检查 catalog/figures.txt）\n";
    my $again = $used->{$slug}++; $w ||= 640;
    my $m = $meta{ $d->{id} }; my $p = $paper{ $d->{id} };
    my $pre = $d->{tier} == $tier ? '' : "../$TIER{$d->{tier}}[0]/";
    my $alt = $d->{zh}; $alt =~ s/"/&quot;/g;
    my $img = qq{<p align="center"><a href="${pre}svg/$slug.svg"><img src="${pre}svg/$slug.svg" width="$w" alt="$alt"></a></p>\n\n};
    return $img . "> **$d->{zh}**（这张图前面已经出现过，出处、讲解和用色见上文）\n" if $again;    # 同一页里第二次引用：只放图
    return $img
         . "> **$d->{zh}** — " . authors_short($m->[3]) . ", *$m->[2]*, **$p->{venue}**，" . fig_label($d->{figno}, 1) . " · [arXiv:$d->{id}](https://arxiv.org/abs/$d->{id}) · [$d->{lname}]($d->{lurl})"
         . ($d->{lname} =~ /ND/ ? "（禁止改画）" : '') . "  \n"
         . ($d->{exp} ne "" ? "> **讲解**：$d->{exp}  \n" : "")
         . chart_line($d)
         . ($d->{chroma} ? qq{> 用色：<img src="${pre}palette/$slug.svg" height="28" alt="palette">}
            : $d->{raster} ? '> 用色：颜色在图里内嵌的位图上，没有提取' : '> 用色：纯黑白灰') . "\n"
}
sub stats_block {    # {{stats:名字}} -> catalog/stats/名字.md（tools/chart_stats.pl 生成的统计表）
    my $name = shift;
    open my $h, '<:encoding(UTF-8)', "$root/catalog/stats/$name.md" or return "> ⚠️ 找不到统计表 `$name`（先运行 perl tools/chart_stats.pl）\n";
    local $/; my $t = <$h>; close $h; $t =~ s/\s+\z/\n/;
    return $t;
}
sub chart_line {    # 结果图多一行：图型、用途、导出这张图的软件
    my $d = shift; my $c = $chart{ $d->{slug} } or return '';
    my $tool = $fmeta{ $d->{slug} } ? $fmeta{ $d->{slug} }{tool} : '';
    return "> 图型：$c->{type} · 用途：$c->{use}" . ($tool && $tool ne '未记录' ? " · 绘图工具：$tool" : '') . "  \n";
}
sub part_img {    # {{part:id 宽度}}：零件裁剪图，放在表格单元格里（所以宽度用空格分隔，不用竖线），图下一行小字注明裁自哪张图
    my ($pid, $w, $tier) = @_;
    my $p = $part{$pid} or return "⚠️ 找不到零件图 `$pid`（请检查 catalog/parts.txt）";
    my $d = $p->{fig}; $w ||= 160;
    my $pre = $d->{tier} == $tier ? '' : "../$TIER{$d->{tier}}[0]/";
    return qq{<a href="${pre}parts/$pid.svg"><img src="${pre}parts/$pid.svg" width="$w" alt="$p->{zh}"></a><br>}
         . qq{<sub>裁自 <a href="${pre}svg/$d->{slug}.svg">$p->{cite}, Fig. $d->{figno}</a> · $d->{lname}</sub>};
}
for my $tier (sort keys %TIER) {
    my $dir = "$root/$TIER{$tier}[0]";
    next unless -e "$dir/notes.md";
    open my $n, '<:encoding(UTF-8)', "$dir/notes.md" or die $!; my $text = do { local $/; <$n> }; close $n;
    $text =~ s/\r//g;
    my %used;
    $text =~ s/^\{\{stats:([\w-]+)\}\}[ \t]*$/stats_block($1)/gem;
    $text =~ s/\{\{fig:([\w.-]+?)(?:\|(\d+))?\}\}/fig_block($1, $2, \%used, $tier)/ge;
    $text =~ s/\{\{part:([\w.-]+?)(?:[|\s]\s*(\d+))?\}\}/part_img($1, $2, $tier)/ge;
    my @rest = grep { $_->{tier} == $tier && !$used{ $_->{slug} } } @done;
    $text .= "\n## 本层其余图\n\n" . join("\n", map { fig_block($_->{slug}, 520, \%used, $tier) } @rest) if @rest;
    open my $o, '>:encoding(UTF-8)', "$dir/README.md" or die $!;
    print $o "<!-- 本文件由 tools/build.pl 根据同目录的 notes.md 生成；请改 notes.md 后重新运行 perl tools/build.pl -->\n\n$text";
    close $o;
    print "README  $TIER{$tier}[0]: ", scalar(keys %used), " figures placed", (@rest ? " (" . scalar(@rest) . " auto-appended)" : ''), "\n";
}

# ---- PALETTES.md（每张图的实际用色 + 配色体系判断）----
open my $pm, '>:encoding(UTF-8)', "$root/PALETTES.md" or die $!;
print $pm "# 顶刊顶会原图配色数据（自动生成，勿手改）\n\n";
print $pm "由 `tools/build.pl` 从每张 SVG 的 fill / stroke 中提取。“彩色”指三通道差值大于 16 的颜色，黑白灰单列为“中性色”；颜色按出现次数排序，不代表面积占比。\n";
print $pm "“配色体系”一栏把颜色与 `catalog/known_palettes.txt` 里的常见绘图工具默认色板逐一比对（每通道容差 ±2），`a/b` 表示 b 个彩色中有 a 个命中。解读见 [STYLE.md](STYLE.md)。\n\n";
print $pm "## 汇总\n\n结构图（第 1–5 层）和结果图（第 6 层）分开统计：两类图用的绘图工具不同，结果图另外多比对了一组数据绘图工具的色板（`catalog/known_palettes_plots.txt`）。\n\n";
for my $grp ([ '结构图（第 1–5 层）', sub { $_[0] != $RESULT_TIER }, 'STYLE.md' ], [ '结果图（第 6 层）', sub { $_[0] == $RESULT_TIER }, "$TIER{$RESULT_TIER}[0]/README.md" ]) {
    my ($gname, $in, $doc) = @$grp;
    my @g = grep { $in->($_->{tier}) } @done; next unless @g;
    my (%dom, %anyhit, $ncolor, $nbitmap);
    for my $d (@g) {
        unless ($d->{chroma}) { $nbitmap++ if $d->{raster}; next }
        $ncolor++;
        my ($top) = sort { $d->{fam}{$b} <=> $d->{fam}{$a} || $a cmp $b } keys %{ $d->{fam} };
        $anyhit{$_}++ for keys %{ $d->{fam} };
        $dom{ (defined $top && $d->{fam}{$top} * 2 >= $d->{chroma}) ? $top : '自定义 / 未识别' }++;
    }
    $ncolor //= 0; $nbitmap //= 0;
    print $pm "### $gname\n\n共 ", scalar(@g), " 张图：$ncolor 张的矢量部分用了彩色，", scalar(@g) - $ncolor - $nbitmap, " 张为纯黑白灰",
        ($nbitmap ? "，另有 $nbitmap 张的颜色在内嵌的位图里（热力图、截图、照片等），提取不到，不计入下表" : ''), "。解读见 [$doc]($doc)。\n\n";
    print $pm "| 配色体系 | 作为主色板的图数（命中 ≥ 一半彩色） | 至少出现一种颜色的图数 |\n|---|---|---|\n";
    for my $k (sort { ($dom{$b} // 0) <=> ($dom{$a} // 0) || ($anyhit{$b} // 0) <=> ($anyhit{$a} // 0) || $a cmp $b } keys %{ { %dom, %anyhit } }) {
        print $pm "| $k | ", ($dom{$k} // 0), " | ", ($anyhit{$k} // '—'), " |\n";
    }
    print $pm "\n";
}
for my $tier (sort keys %TIER) {
    my @d = grep { $_->{tier} == $tier } @done; next unless @d;
    print $pm "## $TIER{$tier}[1]\n\n| 图 | 色卡 | 彩色（按出现次数） | 中性色 | 配色体系 |\n|---|---|---|---|---|\n";
    for my $d (@d) {
        my $dir = $TIER{$tier}[0];
        my @h = @{ $d->{hexes} }; my $more = @h > 12 ? " …(+" . (@h - 12) . ")" : ''; @h = @h[0 .. 11] if @h > 12;
        my @n = @{ $d->{neutrals} }; @n = @n[0 .. 3] if @n > 4;
        printf $pm "| [%s](%s/svg/%s.svg) | ![](%s/palette/%s.svg) | %s | %s | %s |\n",
            $d->{slug}, $dir, $d->{slug}, $dir, $d->{slug},
            (@h ? join(' ', map { "`$_`" } @h) . $more : $d->{raster} ? '（在内嵌位图里，未提取）' : '（无）'), join(' ', map { "`$_`" } @n), ($d->{famstr} || '—');
    }
    print $pm "\n";
}
close $pm;

# ---- gallery.html（本地总览页，双击即可浏览全部图）----
sub esc { my $s = shift // ''; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s =~ s/"/&quot;/g; $s }
open my $go, '>:encoding(UTF-8)', "$root/gallery.html" or die $!;
print $go <<'HTML';
<!DOCTYPE html>
<html lang="zh-CN"><head><meta charset="utf-8"><title>I_LOVE_HARDWARE 图库总览</title>
<style>
body{font-family:"Segoe UI","Microsoft YaHei",sans-serif;margin:24px;background:#f4f4f2;color:#222}
h1{font-size:22px} h2{font-size:18px;margin-top:36px;border-bottom:2px solid #999;padding-bottom:4px}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(360px,1fr));gap:16px}
.card{background:#fff;border:1px solid #ccc;border-radius:6px;padding:12px;display:flex;flex-direction:column}
.card .fig{height:240px;display:flex;align-items:center;justify-content:center;background:#fff}
.card .fig img{max-width:100%;max-height:240px}
.card h3{font-size:14px;margin:10px 0 4px} .card p{font-size:12px;margin:2px 0;color:#555}
.card .pal{line-height:0} .chip{display:inline-block;width:22px;height:14px;border:1px solid #bbb;margin:0 2px 2px 0} code{font-size:11px}
body.compact{margin:6px} body.compact h1,body.compact h1+p{display:none} body.compact h2{font-size:13px;margin:8px 0 4px}
body.compact .grid{grid-template-columns:repeat(4,1fr);gap:6px} body.compact .card{padding:4px} body.compact .card .fig{height:150px}
body.compact .card .fig img{max-height:150px} body.compact .card h3,body.compact .card p{display:none} body.compact .card p:last-child{display:block;margin:0}
body.compact code{font-size:9px}
</style></head><body>
<script>if(location.hash==="#compact")document.body.classList.add("compact")</script>
<h1>I_LOVE_HARDWARE 图库总览（由 tools/build.pl 自动生成）</h1>
<p>所有图均为顶刊顶会论文作者原图，仅做 PDF→SVG 格式转换。点击图片打开 SVG 原文件。</p>
HTML
for my $tier (sort keys %TIER) {
    my @d = grep { $_->{tier} == $tier } @done; next unless @d;
    print $go "<h2>", esc($TIER{$tier}[1]), "（", scalar(@d), " 张）</h2>\n<div class=\"grid\">\n";
    for my $d (@d) {
        my $m = $meta{$d->{id}}; my $p = $paper{$d->{id}}; my $dir = $TIER{$tier}[0];
        print $go qq{<div class="card"><a class="fig" href="$dir/svg/$d->{slug}.svg"><img loading="lazy" src="$dir/svg/$d->{slug}.svg" alt=""></a>},
            "<h3>", esc($d->{zh}), "</h3>",
            "<p>", esc(authors_short($m->[3])), " · <b>", esc($p->{venue}), "</b> · ", esc($d->{figno} eq 'src' ? '源码包内的图' : "Fig. $d->{figno}"), " · ", esc($d->{lname}), "</p>",
            "<p><i>", esc($m->[2]), "</i></p>",
            q{<p class="pal">}, join("", map { qq{<span class="chip" style="background:$_" title="$_"></span>} } grep { defined } (@{ $d->{hexes} })[0 .. 11], (@{ $d->{neutrals} })[0 .. 3]), "</p>",
            "<p><code>", esc($d->{slug}), "</code></p></div>\n";
    }
    print $go "</div>\n";
}
print $go "</body></html>\n";
close $go;
printf "\n%d figures built, %d skipped\n", scalar(@done), scalar(@skipped);
