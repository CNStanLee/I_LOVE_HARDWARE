#!/usr/bin/perl
# 把五层说明、画法与配色总结、索引清单编成一本手机版式的 PDF 图册。
# 用法: perl tools/build_book.pl        （需先运行 perl tools/build.pl）
# 输出: book/hardware_figure_book.html 与 book/I_LOVE_HARDWARE_book.pdf
#
# 做法: notes.md / STYLE.md / INDEX_ONLY.md  →  单个 HTML（90×160 mm 页面，宽图用横版页）
#       →  无头 Chrome / Edge 打印成 PDF。生成两遍：第一遍定位各章节页码，第二遍把页码填进目录。
use strict;
use warnings;
use utf8;
use File::Basename;
use File::Path 'make_path';
use Cwd 'abs_path';

binmode(STDOUT, ":encoding(UTF-8)"); binmode(STDERR, ":encoding(UTF-8)");
my $root = abs_path(dirname($0) . "/..");
my $out  = "$root/book";
make_path($out, "$root/.cache/book_profile");

my @TIER = (
    [1, '1_fpga_components', 'FPGA 组件与结构'],
    [2, '2_asic_components', 'ASIC 组件与结构'],
    [3, '3_fpga_arithmetic', 'FPGA 运算结构'],
    [4, '4_nn_accelerators', '神经网络加速器结构'],
    [5, '5_sparse_unrolled', '稀疏运算引擎与全展开图'],
);
my %DIR = map { $_->[0] => $_->[1] } @TIER;

# ---------- 读入图的数据 ----------
my (%F, @Forder);
{
    open my $h, '<:encoding(UTF-8)', "$root/catalog/figures_built.tsv" or die "先运行 perl tools/build.pl\n";
    my @col = split /\t/, scalar(<$h>); chomp $col[-1];
    while (<$h>) {
        chomp; my @v = split /\t/, $_, -1; my %r; @r{@col} = @v;
        $F{ $r{slug} } = \%r; push @Forder, $r{slug};
    }
    close $h;
}
sub slurp { my $f = shift; open my $h, '<:encoding(UTF-8)', $f or die "$f: $!"; local $/; my $t = <$h>; close $h; $t =~ s/\r//g; $t }

# 个别图（Illustrator 导出、带大量滤镜和遮罩）会让浏览器的 PDF 输出崩溃，书里改用从原始 PDF 渲染的高分辨率位图
my %RASTER = map { $_ => 1 } qw(topk_spmv_multicore__topkspmv2021);
my %SRCFILE;
{
    open my $h, q{<:encoding(UTF-8)}, "$root/catalog/figures.txt" or die $!;
    while (<$h>) { next if /^\s*(#|$)/; my @f = map { s/^\s+|\s+$//gr } split /\|/; (my $file = $f[3]) =~ s/#.*//; $SRCFILE{ $f[1] } = "$root/.cache/arxiv/$f[2]/src/$file"; }
    close $h;
}
sub raster_src {
    my $slug = shift;
    make_path("$out/img");
    my $png = "$out/img/$slug.png";
    system("pdftoppm", "-png", "-cropbox", "-singlefile", "-r", "450", $SRCFILE{$slug}, "$out/img/$slug") == 0 or die "pdftoppm failed for $slug\n" unless -s $png;
    return "img/$slug.png";
}

# ---------- 图号：按各章 notes.md 里的出现顺序 ----------
my (%fignum, %notes);
for my $t (@TIER) {
    my ($n, $dir) = @$t;
    $notes{$n} = slurp("$root/$dir/notes.md");
    my $k = 0;
    while ($notes{$n} =~ /\{\{fig:([\w.-]+?)(?:\|\d+)?\}\}/g) {
        my $s = $1; next unless $F{$s} && $F{$s}{tier} == $n && !$fignum{$s};
        $fignum{$s} = "$n-" . ++$k;
    }
    for my $s (grep { $F{$_}{tier} == $n && !$fignum{$_} } @Forder) {    # 正文没引用的图，排在章末
        $fignum{$s} = "$n-" . ++$k; $notes{$n} .= "\n{{fig:$s}}\n";
    }
}

# ---------- Markdown（本仓库用到的子集）→ HTML ----------
my (%ids, @toc, @hrefs, $marker_on);
sub esc { my $s = shift // ''; $s =~ s/&/&amp;/g; $s =~ s/</&lt;/g; $s =~ s/>/&gt;/g; $s =~ s/"/&quot;/g; $s }
sub gh_slug {    # 与 GitHub 生成标题锚点的规则一致
    my $s = shift;
    $s =~ s/\[([^\]]+)\]\([^)]*\)/$1/g; $s =~ s/[`*]//g;
    $s = lc $s; $s =~ s/[^\p{L}\p{N}\p{M} _-]//g; $s =~ s/ /-/g; $s
}
sub code_html {
    my $c = shift;
    return qq{<span class="hx"><i style="background:$c"></i><code>$c</code></span>} if $c =~ /^#[0-9A-Fa-f]{6}$/;
    return '<code>' . esc($c) . '</code>';
}
sub link_html {
    my ($text, $url, $pfx) = @_;
    (my $u = $url) =~ s/&amp;/&/g;
    return qq{<a href="$url">$text</a>} if $u =~ m{^https?://};
    my $t;
    if    ($u =~ m{svg/([\w.-]+)\.svg$})                 { $t = "fig-$1" if $F{$1} }
    elsif ($u =~ /^#(.+)$/)                               { $t = "$pfx--$1" }
    elsif ($u =~ m{(\d)_\w+/README\.md(?:#(.+))?$})      { $t = "ch$1" . (defined $2 ? "--$2" : '') }
    elsif ($u =~ m{STYLE\.md(?:#(.+))?$})                { $t = 'ch6' . (defined $1 ? "--$1" : '') }
    elsif ($u =~ m{INDEX_ONLY\.md(?:#(.+))?$})           { $t = 'idx' . (defined $1 ? "--$1" : '') }
    elsif ($u =~ m{SOURCES\.md})                          { $t = 'src' }
    return $text unless defined $t;                       # 书里没有的文件（README、PALETTES）→ 纯文字
    push @hrefs, $t;
    return qq{<a href="#$t">$text</a>};
}
sub inline {
    my ($s, $pfx) = @_; $s //= q{};
    my @code;
    $s =~ s/`([^`]+)`/push @code, $1; "\x01$#code\x02"/ge;
    $s = esc($s);
    $s =~ s/(\w)\^\(([^)]+)\)/$1<sup>$2<\/sup>/g; $s =~ s/(\w)\^(-?\w+)/$1<sup>$2<\/sup>/g;
    $s =~ s/\[([^\]]+)\]\(([^)\s]+)\)/link_html($1, $2, $pfx)/ge;
    $s =~ s/\*\*(.+?)\*\*/<b>$1<\/b>/g;
    $s =~ s/(?<![A-Za-z0-9*])\*(?!\s)([^*]+?)(?<!\s)\*(?![A-Za-z0-9*])/<i>$1<\/i>/g;
    $s =~ s/\x01(\d+)\x02/code_html($code[$1])/ge;
    return $s;
}
sub swatches {
    my ($f, $max) = @_;
    my @c = split ' ', $f->{chromatic}; my $more = @c > $max ? @c - $max : 0; @c = @c[0 .. $max - 1] if $more;
    my @n = grep { !/^#(000000|FFFFFF)$/ } split ' ', $f->{neutral}; @n = @n[0 .. 2] if @n > 3;
    return '纯黑白灰' unless @c || @n;
    return join('', map { qq{<span class="sw"><i style="background:$_"></i>$_</span>} } @c, @n) . ($more ? qq{<span class="sw">等 +$more</span>} : '');
}
sub is_wide { my ($slug, $tier) = @_; my $f = $F{$slug} or return 0; return $f->{tier} == $tier && $f->{height} > 0 && $f->{width} / $f->{height} >= 2.6 }
sub fig_html {
    my ($slug, $tier, $leadmm) = @_;
    my $f = $F{$slug} or return qq{<p class="warn">（缺图：$slug）</p>};
    my $src = $RASTER{$slug} ? raster_src($slug) : "../$DIR{ $f->{tier} }/svg/$slug.svg";
    my $alt = esc($f->{zh});
    if ($f->{tier} != $tier) {    # 引用别的章里的图：只放小图和指向
        push @hrefs, "fig-$slug";
        return qq{<figure class="fig ref"><img src="$src" alt="$alt"><figcaption><p class="ft">图 $fignum{$slug}　$alt<span class="see">（详见<a href="#fig-$slug">第 $f->{tier} 章</a>）</span></p></figcaption></figure>\n};
    }
    my $wide = is_wide($slug, $tier) ? " wide" : "";
    my $imgstyle = "";
    if ($wide) {    # 横版页可用高度约 73 mm：减去标题、讲解、出处、色卡各占的高度
        my $ncol = () = $f->{chromatic} =~ /#/g;
        my $cap  = 6 + 4.9 * int((length($f->{explain}) + 43) / 44) + 7.5 + ($ncol > 9 ? 7 : 3.8) + 4;
        my $mh   = 73 - $cap - ($leadmm // 0);
        $mh = 46 if $mh > 46; $mh = 20 if $mh < 20;
        $imgstyle = sprintf q{ style="max-height:%.1fmm"}, $mh;
    }
    $ids{"fig-$slug"} = 1;
    my $lic = esc($f->{license}) . ($f->{license} =~ /ND/ ? '（禁止改画）' : '');
    return qq{<figure class="fig$wide" id="fig-$slug"><img src="$src" alt="$alt"$imgstyle><figcaption>}
         . qq{<p class="ft">图 $fignum{$slug}　$alt</p>}
         . ($f->{explain} ne '' ? '<p class="exp">' . inline($f->{explain}, '') . '</p>' : '')
         . qq{<p class="src">出处：} . esc($f->{authors}) . '，<i>' . esc($f->{title}) . '</i>，<b>' . esc($f->{venue}) . "</b>，原图 Fig.&nbsp;" . esc($f->{figno})
         . qq{ · <a href="https://arxiv.org/abs/$f->{arxiv}">arXiv:$f->{arxiv}</a> · $lic} . ($RASTER{$slug} ? " · 本书中此图为高分辨率位图" : $f->{raster} ? " · 含位图" : "") . '</p>'
         . '<p class="pal">' . swatches($f, 12) . '</p>'
         . "</figcaption></figure>\n";
}
sub table_html {
    my ($rows, $pfx, $cards) = @_;
    my @r = map { my $l = $_; $l =~ s/^\s*\|//; $l =~ s/\|\s*$//; [ map { s/^\s+|\s+$//gr } split /\|/, $l, -1 ] } @$rows;
    my $head = shift @r; my $sep = shift @r;
    my @al = map { /:\s*$/ ? ' class="r"' : '' } @$sep;
    if ($cards) {    # 列多、字多的表在手机上改排成卡片；首列写“同上”的行并入上一张卡片
        my @m;
        for my $row (@r) {
            if (@m && $row->[0] eq "同上") { push @{ $m[-1]{extra} }, $row } else { push @m, { row => $row, extra => [] } }
        }
        my $lines = sub { my $row = shift; join("", map { ($row->[$_] // "") ne "" && $row->[$_] ne "同上" ? q{<p><span class="ck">} . esc($head->[$_]) . "</span>" . inline($row->[$_], $pfx) . "</p>" : "" } 1 .. $#$head) };
        return join "", map { my $c = $_; q{<div class="card"><p class="ct">} . inline($c->{row}[0], $pfx) . "</p>" . $lines->($c->{row}) . join("", map { q{<p class="more"></p>} . $lines->($_) } @{ $c->{extra} }) . "</div>\n" } @m;
        return join '', map { my $row = $_;
            '<div class="card"><p class="ct">' . inline($row->[0], $pfx) . '</p>'
          . join('', map { $row->[$_] ne '' ? '<p><span class="ck">' . esc($head->[$_]) . '</span>' . inline($row->[$_], $pfx) . '</p>' : '' } 1 .. $#$head)
          . "</div>\n" } @r;
    }
    my $h = '<table><thead><tr>' . join('', map { "<th$al[$_]>" . inline($head->[$_], $pfx) . '</th>' } 0 .. $#$head) . "</tr></thead><tbody>\n";
    for my $row (@r) { $h .= '<tr>' . join('', map { "<td" . ($al[$_] // '') . '>' . inline($row->[$_] // '', $pfx) . '</td>' } 0 .. $#$head) . "</tr>\n"; }
    return "$h</tbody></table>\n";
}
sub md2html {
    my ($md, $pfx, %o) = @_;
    my @L = split /\n/, $md;
    my ($html, @para, @stack, %seen) = ('');
    my $flush_p = sub {
        return unless @para;
        my $t = shift @para;
        for my $n (@para) { $t .= ($t =~ /[\x{2E80}-\x{9FFF}\x{3000}-\x{303F}\x{FF00}-\x{FFEF}]$/ || $n =~ /^[\x{2E80}-\x{9FFF}\x{3000}-\x{303F}\x{FF00}-\x{FFEF}]/) ? $n : " $n"; }
        @para = ();
        my $cls = $t =~ /^\*\*目录\*\*/ ? ' class="minitoc"' : $t =~ /^\*\*画法要点\*\*/ ? ' class="tip"' : '';
        $html .= "<p$cls>" . inline($t, $pfx) . "</p>\n";
    };
    my $close_l = sub { my $to = shift // -1; while (@stack && $stack[-1]{in} > $to) { my $s = pop @stack; $html .= "</li></$s->{ty}>\n"; } };
    for (my $i = 0; $i < @L; $i++) {
        my $l = $L[$i];
        if ($l =~ /^```/) {    # 代码块
            $flush_p->(); $close_l->();
            my @c; $i++; while ($i < @L && $L[$i] !~ /^```/) { push @c, $L[$i++]; }
            $html .= '<pre>' . esc(join "\n", @c) . "</pre>\n"; next;
        }
        if ($l =~ /^\s*<!--.*-->\s*$/ || $l =~ /^---+\s*$/) { $flush_p->(); $close_l->(); next }
        if ($l =~ /^\s*\{\{fig:([\w.-]+?)(?:\|\d+)?\}\}\s*$/) { $flush_p->(); $close_l->();
            my ($slug, $tier) = ($1, $o{tier} // 0);
            if (is_wide($slug, $tier)) {    # 宽图换横版页：把紧挨在前面的标题一起带到横版页上，免得标题单独落在上一页
                my $lead = "";
                while ($html =~ s{(<h[234] id="[^"]*">(?:(?!</h[234]>).)*</h[234]>\n)\z}{}s) { $lead = $1 . $lead }
                my $leadmm = $lead =~ /<h2/ ? 19 : $lead ne "" ? 8 : 0;
                $html .= qq{<div class="widepg">$lead} . fig_html($slug, $tier, $leadmm) . "</div>\n";
            } else { $html .= fig_html($slug, $tier) }
            next }
        if ($l =~ /^(#{1,4})\s+(.*?)\s*$/) {
            $flush_p->(); $close_l->();
            my ($lv, $t) = (length $1, $2);
            next if $lv == 1;    # 文档大标题由章标题代替
            my $slug = gh_slug($t); my $k = $seen{$slug}++; $slug .= "-$k" if $k;
            my $id = "$pfx--$slug"; $ids{$id} = 1;
            my $mk = '';
            if ($lv == 2) { push @toc, [2, $id, $t]; $mk = qq{<span class="mk">[[T$#toc]]</span>} if $marker_on; }
            $html .= "<h$lv id=\"$id\">" . inline($t, $pfx) . "$mk</h$lv>\n"; next;
        }
        if ($l =~ /^\s*\|/) {    # 表格
            $flush_p->(); $close_l->();
            my @t; while ($i < @L && $L[$i] =~ /^\s*\|/) { push @t, $L[$i++]; } $i--;
            $html .= table_html(\@t, $pfx, $o{cards}); next;
        }
        if ($l =~ /^(\s*)([-*]|\d+\.)\s+(.*)$/) {    # 列表项（按缩进嵌套）
            $flush_p->();
            my ($sp, $mark, $t) = ($1, $2, $3);
            my ($in, $ty) = (length $sp, ($mark =~ /\d/ ? "ol" : "ul"));
            $close_l->($in);
            if (@stack && $stack[-1]{in} == $in && $stack[-1]{ty} ne $ty) { $close_l->($in - 1) }
            if (!@stack || $stack[-1]{in} < $in) { push @stack, { in => $in, ty => $ty }; $html .= "<$ty>"; }
            else { $html .= "</li>\n"; }
            $html .= '<li>' . inline($t, $pfx); next;
        }
        if ($l =~ /^\s*$/) { $flush_p->(); next }
        if (@stack && $l =~ /^\s{2,}\S/) { (my $t = $l) =~ s/^\s+//; $html .= '<br>' . inline($t, $pfx); next }    # 列表项的续行
        $close_l->();
        if ($l =~ /^>\s?(.*)$/) { $flush_p->(); $html .= '<blockquote>' . inline($1, $pfx) . "</blockquote>\n"; next }
        push @para, $l;
    }
    $flush_p->(); $close_l->();
    return $html;
}

# ---------- 附录 B：论文与许可一览（由数据生成）----------
sub papers_html {
    my (%p, @order);
    for my $s (@Forder) { my $f = $F{$s}; push @order, $f->{arxiv} unless $p{ $f->{arxiv} }; push @{ $p{ $f->{arxiv} } }, $s; }
    my $h = '';
    for my $id (@order) {
        my $f = $F{ $p{$id}[0] };
        push @hrefs, map { "fig-$_" } @{ $p{$id} };
        $h .= '<div class="card"><p class="ct">' . esc($f->{title}) . '</p>'
            . '<p>' . esc($f->{authors}) . ' · <b>' . esc($f->{venue}) . '</b></p>'
            . qq{<p><a href="https://arxiv.org/abs/$id">arXiv:$id</a> · } . esc($f->{license}) . ($f->{license} =~ /ND/ ? '（禁止改画）' : '') . '</p>'
            . '<p><span class="ck">收录的图</span>' . join('、', map { qq{<a href="#fig-$_">图 $fignum{$_}</a>} } @{ $p{$id} }) . '</p>'
            . "</div>\n";
    }
    return ($h, scalar @order);
}

# ---------- 组装整本书 ----------
my $CSS = <<'CSS';
@page { size: 90mm 160mm; margin: 9mm 6mm 11mm 6mm;
        @bottom-center { content: counter(page); font: 7pt "Microsoft YaHei", sans-serif; color: #888; } }
@page wide { size: 160mm 90mm; margin: 6mm 7mm 9mm 7mm;
        @bottom-center { content: counter(page); font: 7pt "Microsoft YaHei", sans-serif; color: #888; } }
@page cover { size: 90mm 160mm; margin: 0; @bottom-center { content: none; } }
html { font: 10pt/1.62 "Microsoft YaHei", "PingFang SC", "Noto Sans SC", sans-serif; color: #1a1a1a; }
body { margin: 0; orphans: 2; widows: 2; }
a { color: #2E5C9A; text-decoration: none; }
p { margin: 5pt 0; text-align: left; }
b { font-weight: 700; }
code { font: 0.86em Consolas, "Courier New", monospace; background: #F2F2F2; border-radius: 2pt; padding: 0 1.5pt; overflow-wrap: anywhere; }
pre { font: 7pt/1.4 Consolas, monospace; background: #F5F5F5; padding: 5pt; white-space: pre-wrap; overflow-wrap: anywhere; }
ul { margin: 4pt 0; padding-left: 1.25em; } ol { margin: 4pt 0; padding-left: 1.75em; }
p:has(.hx) { text-align: left; } li { margin: 2.5pt 0; } li > ul, li > ol { margin: 2pt 0; }
h1 { font-size: 17pt; line-height: 1.3; margin: 0 0 10pt; break-before: page; }
h1 .no { display: block; font-size: 9pt; font-weight: 400; color: #6C8EBF; letter-spacing: 1pt; margin-bottom: 2pt; }
h2 { font-size: 12.5pt; line-height: 1.35; margin: 16pt 0 6pt; padding: 3pt 0 3pt 6pt; border-left: 3pt solid #6C8EBF; background: #DAE8FC; break-after: avoid; }
h3 { font-size: 10.5pt; margin: 11pt 0 4pt; color: #2E5C9A; break-after: avoid; }
h4 { font-size: 10pt; margin: 8pt 0 3pt; break-after: avoid; }
.mk { position: absolute; font-size: 1pt; color: #fff; }
p.minitoc { font-size: 8pt; line-height: 1.7; text-align: left; background: #F5F5F5; padding: 4pt 6pt; border-radius: 3pt; }
p.tip { display: block; width: fit-content; margin: 7pt 0 1pt; padding: 0 6pt; font-size: 8.5pt; background: #FFF2CC; border-left: 3pt solid #D6B656; break-after: avoid; }
p.warn { color: #B85450; }
blockquote { margin: 5pt 0; padding: 2pt 8pt; border-left: 2pt solid #ccc; color: #555; font-size: 9pt; }

figure { margin: 10pt 0 13pt; break-inside: avoid; }
figure img { display: block; width: 100%; height: auto; max-height: 82mm; object-fit: contain; box-sizing: border-box; border: 0.4pt solid #D9D9D9; padding: 2pt; background: #fff; }
.widepg { page: wide; } .widepg h2, .widepg h3, .widepg h4 { margin-top: 0; }
figure.wide { margin: 0; }
figure.wide img { max-height: 44mm; }
figure.ref img { max-height: 42mm; }
figcaption p { margin: 2.5pt 0; text-align: left; }
.ft { font-size: 9pt; font-weight: 700; margin-top: 5pt !important; }
.ft .see { font-weight: 400; color: #666; }
.exp { font-size: 9pt; line-height: 1.55; }
.src { font-size: 6.6pt; line-height: 1.4; color: #555; }
.pal { font: 5.6pt/1.5 Consolas, monospace; color: #555; }
.sw { display: inline-flex; align-items: center; margin-right: 3.5pt; white-space: nowrap; }
.sw i { display: inline-block; width: 7pt; height: 7pt; border: 0.3pt solid #999; margin-right: 1.3pt; }
.hx { white-space: nowrap; } .hx i { display: inline-block; width: 0.8em; height: 0.8em; border: 0.3pt solid #888; margin-right: 1.5pt; vertical-align: -0.08em; }

table { width: 100%; border-collapse: collapse; margin: 6pt 0; font-size: 7.2pt; line-height: 1.4; }
th, td { border: 0.4pt solid #BFBFBF; padding: 2pt 3pt; text-align: left; vertical-align: top; overflow-wrap: anywhere; }
th { background: #DAE8FC; font-weight: 700; } th.r, td.r { text-align: right; white-space: nowrap; }
tr { break-inside: avoid; } td code { font-size: 0.92em; padding: 0; background: none; }
.card { margin: 6pt 0; padding: 4pt 7pt; border: 0.4pt solid #D9D9D9; border-left: 3pt solid #6C8EBF; border-radius: 2pt; font-size: 8.3pt; line-height: 1.5; break-inside: avoid; }
.card p { margin: 1.5pt 0; text-align: left; } .card .ct { font-weight: 700; font-size: 8.8pt; } .card .more { border-top: 0.4pt dashed #BFBFBF; margin: 3pt 0; height: 0; }
.ck { display: inline-block; margin-right: 4pt; padding: 0 3pt; font-size: 7pt; color: #2E5C9A; background: #DAE8FC; border-radius: 2pt; }

.cover { page: cover; height: 160mm; box-sizing: border-box; padding: 26mm 9mm 0; background: #fff; position: relative; break-after: page; }
.cover .bar { display: flex; height: 3.2mm; margin-bottom: 9mm; } .cover .bar i { flex: 1; }
.cover .t1 { font-size: 27pt; font-weight: 700; line-height: 1.25; }
.cover .t2 { font-size: 11pt; margin-top: 5mm; color: #333; line-height: 1.6; }
.cover .t3 { font-size: 9pt; margin-top: 9mm; color: #555; line-height: 1.8; }
.cover .t4 { position: absolute; left: 9mm; right: 9mm; bottom: 11mm; font-size: 7.5pt; color: #777; line-height: 1.6; }
.toc .tl a { display: flex; align-items: baseline; color: #1a1a1a; } .toc .tl .t { flex: 1; } .toc .tl .pg { min-width: 2.4em; text-align: right; color: #666; font-size: 8pt; }
.toc .l1 { margin-top: 7pt; font-weight: 700; font-size: 10pt; } .toc .l2 { font-size: 8.6pt; padding-left: 1.1em; line-height: 1.75; }
CSS

sub build_html {
    my ($pages) = @_;    # undef = 第一遍（带页码定位标记）
    $marker_on = !defined $pages;
    %ids = (); @toc = (); @hrefs = ();
    my $body = '';
    my $chapter = sub {
        my ($id, $no, $title, $content) = @_;
        $ids{$id} = 1; push @toc, [1, $id, ($no ? "$no　" : '') . $title];
        my $mk = $marker_on ? qq{<span class="mk">[[T$#toc]]</span>} : '';
        return qq{<section><h1 id="$id">} . ($no ? qq{<span class="no">$no</span>} : '') . esc($title) . "$mk</h1>\n";
    };
    for my $t (@TIER) {
        my ($n, $dir, $name) = @$t;
        (my $md = $notes{$n}) =~ s/本页/本章/g;
        my $head = $chapter->("ch$n", "第 $n 章", $name);
        $body .= $head . md2html($md, "ch$n", tier => $n) . "</section>\n";
    }
    $body .= $chapter->('ch6', '第 6 章', '画法与配色总结') . md2html(slurp("$root/STYLE.md"), 'ch6') . "</section>\n";
    $body .= $chapter->('idx', '附录 A', '值得学但未收录的经典图') . md2html(slurp("$root/INDEX_ONLY.md") =~ s/\n---\s*\n+## 这份清单怎么来的.*\z/\n/sr, "idx", cards => 1) . "</section>\n";
    my ($ph, $np) = papers_html();
    $body .= $chapter->('src', '附录 B', '论文与许可一览')
           . "<p>本书的 " . scalar(@Forder) . " 张图来自下面 $np 篇论文。会议 / 期刊信息取自作者在 arXiv 上填写的发表信息；原图号按 arXiv 版源码顺序推得，和正式出版版本可能差一两位。带“禁止改画”的是 ND 许可，只能原样使用。</p>\n$ph</section>\n";

    # 目录
    my $tocs = qq{<section class="toc"><h1 id="toc">目录</h1>\n};
    for my $i (0 .. $#toc) {
        my ($lv, $id, $t) = @{ $toc[$i] };
        my $pg = defined $pages ? ($pages->{$i} // '') : '000';
        push @hrefs, $id;
        (my $plain = $t) =~ s/[`*]//g;
        $tocs .= qq{<div class="tl l$lv"><a href="#$id"><span class="t">} . esc($plain) . qq{</span><span class="pg">$pg</span></a></div>\n};
    }
    $tocs .= "</section>\n";

    my $nfig = scalar @Forder;
    my $cover = <<"HTML";
<div class="cover">
  <div class="bar"><i style="background:#6C8EBF"></i><i style="background:#82B366"></i><i style="background:#D79B00"></i><i style="background:#D6B656"></i><i style="background:#B85450"></i><i style="background:#9673A6"></i></div>
  <div class="t1">硬件结构图册</div>
  <div class="t2">顶刊顶会论文里的<br>FPGA、ASIC 与加速器结构图<br>知识要点 · 画法 · 配色</div>
  <div class="t3">$nfig 张论文原图 · $np 篇论文 · 5 个层次<br>FPGA 组件 / ASIC 组件 / FPGA 运算结构<br>神经网络加速器 / 稀疏引擎与全展开图</div>
  <div class="t4">I_LOVE_HARDWARE · 手机版<br>书中的图均为原论文作者所作，按各自的 Creative Commons 许可收录，出处见每张图下方和附录 B。</div>
</div>
HTML
    my $preface = <<"HTML";
<section><h1 id="preface">怎么读这本图册</h1>
<h3>这是什么</h3>
<p>这本图册把 FPGA、ASIC 和各类加速器里常见的资源与结构，按“顶刊顶会论文里是怎么画的”整理成五章，第 6 章归纳这些图的画法和配色。全书 $nfig 张图<b>都是论文作者的原图</b>：从 arXiv 的论文源码包里取出矢量图，只做了格式转换，没有重画，也没有修改。</p>
<h3>每张图下面有什么</h3>
<ul>
<li><b>图号和标题</b>：如“图 3-1”，表示第 3 章第 1 张。</li>
<li><b>讲解</b>：这张图画的是什么，看的时候注意哪里。重点图在正文里另有“画法要点”。</li>
<li><b>出处</b>：作者、论文题目、会议或期刊、论文里的原图号、arXiv 链接、许可。</li>
<li><b>用色</b>：这张图实际用到的颜色和十六进制色值，可以直接抄去用。</li>
</ul>
<h3>在手机上怎么看</h3>
<ul>
<li>页面是按手机屏幕比例排的，竖屏连续滚动即可。</li>
<li><b>很宽的图单独排在横版页面上</b>，看到横版页时把手机横过来，图就是满屏的。</li>
<li>所有图都是矢量的，双指放大不会糊，图里的小字放大后都能看清。</li>
<li>目录和正文里的蓝色文字可以点击跳转；阅读器的“大纲 / 书签”里也有完整的章节目录。</li>
</ul>
<h3>关于来源和许可</h3>
<p>只收录了 Creative Commons 许可的论文，每张图沿用原论文的许可。标了“禁止改画”的图（ND 许可）只能原样使用。引用时请引用原论文。很多经典论文的图因为许可不允许再分发而没有收录，它们的出处和图号列在<a href="#idx">附录 A</a>。</p>
</section>
HTML
    push @hrefs, 'idx'; $ids{$_} = 1 for qw(preface toc);

    # 核对书内链接：找不到目标的链接退化成普通文字
    my %bad = map { $_ => 1 } grep { !$ids{$_} } @hrefs;
    my $html = $cover . $preface . $tocs . $body;
    for my $b (keys %bad) { my $q = quotemeta $b; $html =~ s{<a href="#$q">(.*?)</a>}{$1}g; }
    my (%short, $k);
    for my $id (sort keys %ids) { $short{$id} = "s" . ++$k if $id =~ /--/; }
    $html =~ s{(id="|href="#)([^"]+)"}{ $1 . ($short{$2} // $2) . q{"} }ge;
    return (qq{<!DOCTYPE html>\n<html lang="zh-CN"><head><meta charset="utf-8"><title>硬件结构图册</title>\n<style>\n$CSS</style></head><body>\n$html</body></html>\n}, [ sort keys %bad ]);
}

# ---------- 打印成 PDF ----------
my ($browser) = grep { -e $_ } (
    '/c/Program Files/Google/Chrome/Application/chrome.exe',
    '/c/Program Files (x86)/Google/Chrome/Application/chrome.exe',
    '/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
    '/c/Program Files/Microsoft/Edge/Application/msedge.exe',
);
die "找不到 Chrome 或 Edge\n" unless $browser;
sub winpath { my ($flag, $p) = @_; my $w = `cygpath $flag "$p"`; chomp $w; $w }
my $html_file = "$out/hardware_figure_book.html";
my $pdf_file  = "$out/I_LOVE_HARDWARE_book.pdf";
sub print_pdf {
    my ($html) = @_;
    open my $h, '>:encoding(UTF-8)', $html_file or die $!; print $h $html; close $h;
    unlink $pdf_file;
    (my $url = 'file:///' . winpath('-m', $html_file)) =~ s/ /%20/g;
    system($browser, '--headless=new', '--disable-gpu', '--no-pdf-header-footer', '--generate-pdf-document-outline',
           '--user-data-dir=' . winpath('-w', "$root/.cache/book_profile"),
           '--print-to-pdf=' . winpath('-w', $pdf_file), $url) == 0 or die "浏览器打印失败\n";
    die "没有生成 PDF\n" unless -s $pdf_file;
}

print "第一遍：排版并定位章节页码 …\n";
my ($html1, $bad) = build_html(undef);
print "  书内无法解析的链接（已退化为普通文字）：@$bad\n" if @$bad;
print_pdf($html1);
my %page;
{
    my $txt = `pdftotext -enc UTF-8 "$pdf_file" -`;
    my $p = 0;
    for my $pg (split /\f/, $txt) { $p++; while ($pg =~ /\[\[T(\d+)\]\]/g) { $page{$1} //= $p } }
}
my $ntoc = scalar @toc;
printf "  目录项 %d 个，定位到页码 %d 个\n", $ntoc, scalar(keys %page);

print "第二遍：填入目录页码并生成最终 PDF …\n";
my ($html2) = build_html(\%page);
print_pdf($html2);
my $info = `pdfinfo "$pdf_file"`;
my ($pages) = $info =~ /Pages:\s+(\d+)/;
printf "完成：%s  共 %s 页，%.1f MB\n", $pdf_file, $pages // '?', (-s $pdf_file) / 1048576;
