#!/usr/bin/perl
# 把六层说明、画法与配色总结、索引清单编成 PDF 图册。有两个版式：
#   A4 打印版（默认）   book/I_LOVE_HARDWARE_book_A4.pdf   210×297 mm，图文混排，适合打印
#   手机版（--phone）   book/I_LOVE_HARDWARE_book.pdf      90×160 mm，宽图用横版页
# 用法: perl tools/build_book.pl [--phone | --all]        （需先运行 perl tools/build.pl）
# 输出: 上面的 PDF，以及同目录下对应的 HTML（hardware_figure_book_A4.html / hardware_figure_book.html）
#
# 做法: notes.md / STYLE.md / INDEX_ONLY.md  →  单个 HTML  →  无头 Chrome / Edge 打印成 PDF。
#       生成两遍：第一遍定位各章节页码，第二遍把页码填进目录。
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

my %ED = (
    a4    => { name => 'A4 打印版', html => 'hardware_figure_book_A4.html', pdf => 'I_LOVE_HARDWARE_book_A4.pdf' },
    phone => { name => '手机版',    html => 'hardware_figure_book.html',    pdf => 'I_LOVE_HARDWARE_book.pdf' },
);
die "用法: perl tools/build_book.pl [--phone | --all]\n" if grep { !/^--(phone|all)$/ } @ARGV;
my @todo = (grep { $_ eq '--all' } @ARGV) ? qw(a4 phone) : @ARGV ? qw(phone) : qw(a4);
my $A4;          # 当前排的是不是 A4 版
my $TW = 176;    # A4 版心宽度（mm）= 210 减去左右页边距

my @TIER = (
    [1, '1_fpga_components', 'FPGA 组件与结构'],
    [2, '2_asic_components', 'ASIC 组件与结构'],
    [3, '3_fpga_arithmetic', 'FPGA 运算结构'],
    [4, '4_nn_accelerators', '神经网络加速器结构'],
    [5, '5_sparse_unrolled', '稀疏运算引擎与全展开图'],
    [6, '6_result_figures',  '结果图：实验数据怎么画'],
);
my $STYLE_CH = @TIER + 1;    # “画法与配色总结”（STYLE.md）排在各层之后
my %DIR = map { $_->[0] => $_->[1] } @TIER;

# ---------- 读入图和零件图的数据 ----------
sub read_tsv {
    my ($file, $key) = @_;
    open my $h, '<:encoding(UTF-8)', $file or return;
    my (%by, @order);
    my @col = map { s/\r?\n\z//r } split /\t/, scalar(<$h>);
    while (<$h>) {
        s/\r?\n\z//; my @v = split /\t/, $_, -1; my %r; @r{@col} = @v;
        $by{ $r{$key} } = \%r; push @order, $r{$key};
    }
    close $h;
    return (\%by, \@order);
}
my ($F, $Forder) = read_tsv("$root/catalog/figures_built.tsv", 'slug') or die "先运行 perl tools/build.pl\n";
my %F = %$F; my @Forder = @$Forder;
my ($P) = read_tsv("$root/catalog/parts_built.tsv", 'id');    # 零件裁剪图，见 catalog/parts.txt
my %PART = %{ $P // {} };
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
    $notes{$n} =~ s{^\{\{stats:([\w-]+)\}\}[ \t]*$}{ -e "$root/catalog/stats/$1.md" ? slurp("$root/catalog/stats/$1.md") =~ s/\s+\z//r : "（缺统计表 $1，先运行 perl tools/build.pl）" }gem;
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
my (%ids, @toc, @hrefs, %figdone, $marker_on);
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
    elsif ($u =~ m{STYLE\.md(?:#(.+))?$})                { $t = "ch$STYLE_CH" . (defined $1 ? "--$1" : '') }
    elsif ($u =~ m{INDEX_ONLY\.md(?:#(.+))?$})           { $t = 'idx' . (defined $1 ? "--$1" : '') }
    elsif ($u =~ m{SOURCES\.md})                          { $t = 'src' }
    return $text unless defined $t;                       # 书里没有的文件（README、PALETTES）→ 纯文字
    push @hrefs, $t;
    return qq{<a href="#$t">$text</a>};
}
sub part_html {    # {{part:id 宽度}}：从整图里裁出的零件小图，图下一行小字指回整图
    my ($id, $w) = @_;
    my $p = $PART{$id} or return qq{<span class="warn">（缺零件图：$id）</span>};
    my $f = $F{ $p->{slug} };
    push @hrefs, "fig-$p->{slug}";
    return sprintf(q{<span class="part"><img src="../%s/parts/%s.svg" alt="%s" style="width:%.1fmm">}, $DIR{ $p->{tier} }, $id, esc($p->{zh}), $w * 0.25)
         . qq{<span class="pc">裁自<a href="#fig-$p->{slug}">图 $fignum{ $p->{slug} }</a> · } . esc($p->{cite}) . ' · ' . esc($f->{license}) . '</span></span>';
}
sub inline {
    my ($s, $pfx) = @_; $s //= q{};
    my @code;
    $s =~ s/`([^`]+)`/push @code, $1; "\x01$#code\x02"/ge;
    $s = esc($s);
    $s =~ s/&lt;br\s*\/?&gt;/<br>/g;
    $s =~ s/(\w)\^\(([^)]+)\)/$1<sup>$2<\/sup>/g; $s =~ s/(\w)\^(-?\w+)/$1<sup>$2<\/sup>/g;
    $s =~ s/\[([^\]]+)\]\(([^)\s]+)\)/link_html($1, $2, $pfx)/ge;
    $s =~ s/\*\*(.+?)\*\*/<b>$1<\/b>/g;
    $s =~ s/(?<![A-Za-z0-9*])\*(?!\s)([^*]+?)(?<!\s)\*(?![A-Za-z0-9*])/<i>$1<\/i>/g;
    $s =~ s/\x01(\d+)\x02/code_html($code[$1])/ge;
    $s =~ s/\x03([\w.-]+):(\d+)\x04/part_html($1, $2)/ge;
    return $s;
}
sub swatches {
    my ($f, $max) = @_;
    my @c = split ' ', $f->{chromatic}; my $more = @c > $max ? @c - $max : 0; @c = @c[0 .. $max - 1] if $more;
    my @n = grep { !/^#(000000|FFFFFF)$/ } split ' ', $f->{neutral}; @n = @n[0 .. 2] if @n > 3;
    return ($f->{raster} ? '颜色在图里内嵌的位图上，没有提取' : '纯黑白灰') unless @c || ($f->{raster} ? 0 : @n);
    return join('', map { qq{<span class="sw"><i style="background:$_"></i>$_</span>} } @c, @n) . ($more ? qq{<span class="sw">等 +$more</span>} : '');
}
sub is_wide { my ($slug, $tier) = @_; return 0 if $A4; my $f = $F{$slug} or return 0; return $f->{tier} == $tier && $f->{height} > 0 && $f->{width} / $f->{height} >= 2.6 }
sub fig_size {    # A4 版：由 notes.md 里写的显示宽度和图的宽高比，定图宽（mm）和排法（side = 图左文右，stack = 图上文下）
    my ($f, $hint, $ref) = @_;
    my $asp  = $f->{height} > 0 ? $f->{width} / $f->{height} : 1.5;
    my $big  = ($hint || 0) >= 700;    # 内容很密的图：排满版心
    my $hmax = $ref ? 56 : $big ? 104 : 82;
    my $side = 0.64 * $TW;
    my $col  = $f->{tier} == 6 && !$big;    # 结果图按它在论文里的版面排：单栏图（宽度写 700 以下）排在左边，通栏图排满版心
    my $w    = $big || ($asp >= 2.6 && !$col) ? $TW : ($hint || 600) * 0.22;
    $w = $side if !$big && ($asp < 1.9 || $col) && $w > $side;    # 不太宽的图一律图左文右，说明不另占纵向空间
    $w = $hmax * $asp if $w > $hmax * $asp;
    $w = 40 if $w < 40;
    return ($w, $w <= $side ? 'side' : 'stack');
}
sub fig_html {
    my ($slug, $tier, $leadmm, $hint) = @_;
    my $f = $F{$slug} or return qq{<p class="warn">（缺图：$slug）</p>};
    my $src = $RASTER{$slug} ? raster_src($slug) : "../$DIR{ $f->{tier} }/svg/$slug.svg";
    my $alt = esc($f->{zh});
    my $other = $f->{tier} != $tier;
    if ($other || $figdone{$slug}++) {    # 别的章里的图、本章前面已经出现过的图：只放小图和指向
        push @hrefs, "fig-$slug";
        my $st  = $A4 ? sprintf(q{ style="width:%.1fmm"}, (fig_size($f, $hint, 1))[0]) : '';
        my $see = $other ? qq{详见<a href="#fig-$slug">第 $f->{tier} 章</a>} : qq{前面已出现，讲解见<a href="#fig-$slug">图 $fignum{$slug}</a>};
        return qq{<figure class="fig ref"><img src="$src" alt="$alt"$st><figcaption><p class="ft">图 $fignum{$slug}　$alt<span class="see">（$see）</span></p></figcaption></figure>\n};
    }
    my ($cls, $figstyle, $imgstyle) = ("", "", "");
    if ($A4) {
        my ($w, $lay) = fig_size($f, $hint);
        $cls = " $lay"; $figstyle = sprintf q{ style="--w:%.1fmm"}, $w;
    } elsif (is_wide($slug, $tier)) {    # 横版页可用高度约 73 mm：减去标题、讲解、出处、色卡各占的高度
        my $ncol = () = $f->{chromatic} =~ /#/g;
        my $cap  = 6 + 4.9 * int((length($f->{explain}) + 43) / 44) + 7.5 + ($ncol > 9 ? 7 : 3.8) + 4;
        my $mh   = 73 - $cap - ($leadmm // 0);
        $mh = 46 if $mh > 46; $mh = 20 if $mh < 20;
        $cls = " wide"; $imgstyle = sprintf q{ style="max-height:%.1fmm"}, $mh;
    }
    $ids{"fig-$slug"} = 1;
    my $lic = esc($f->{license}) . ($f->{license} =~ /ND/ ? '（禁止改画）' : '');
    return qq{<figure class="fig$cls" id="fig-$slug"$figstyle><img src="$src" alt="$alt"$imgstyle><figcaption>}
         . qq{<div class="c1"><p class="ft">图 $fignum{$slug}　$alt</p>}
         . ($f->{explain} ne '' ? '<p class="exp">' . inline($f->{explain}, '') . '</p>' : '')
         . (($f->{chart} // '') ne '' ? '<p class="kind"><b>图型</b> ' . esc($f->{chart}) . '　<b>用途</b> ' . esc($f->{use})
              . (($f->{tool} // '') ne '' && $f->{tool} ne '未记录' ? '　<b>工具</b> ' . esc($f->{tool}) : '') . '</p>' : '')
         . qq{</div><div class="c2"><p class="src">出处：} . esc($f->{authors}) . '，<i>' . esc($f->{title}) . '</i>，<b>' . esc($f->{venue}) . '</b>，'
         . ($f->{figno} eq 'src' ? '源码包内的图（arXiv 版正文未使用）' : "原图 Fig.&nbsp;" . esc($f->{figno}))
         . qq{ · <a href="https://arxiv.org/abs/$f->{arxiv}">arXiv:$f->{arxiv}</a> · $lic} . ($RASTER{$slug} ? " · 本书中此图为高分辨率位图" : $f->{raster} ? " · 含位图" : "") . '</p>'
         . '<p class="pal">' . swatches($f, 12) . '</p>'
         . "</div></figcaption></figure>\n";
}
sub table_html {
    my ($rows, $pfx, $cards) = @_;
    my @r = map { my $l = $_; $l =~ s/^\s*\|//; $l =~ s/\|\s*$//; [ map { s/^\s+|\s+$//gr } split /\|/, $l, -1 ] } @$rows;
    my $head = shift @r; my $sep = shift @r;
    my @al = map { /:\s*$/ ? ' class="r"' : '' } @$sep;
    my $parts = grep { /\x03/ } @$rows;
    $cards ||= !$A4 && ($parts || @$head >= 5);
    if ($cards) {    # 列多、字多、带零件图的表在手机上改排成卡片；首列写“同上”的行并入上一张卡片
        my @m;
        for my $row (@r) {
            if (@m && $row->[0] eq "同上") { push @{ $m[-1]{extra} }, $row } else { push @m, { row => $row, extra => [] } }
        }
        my $lines = sub { my $row = shift; join("", map { ($row->[$_] // "") ne "" && $row->[$_] ne "同上" ? q{<p><span class="ck">} . esc($head->[$_]) . "</span>" . inline($row->[$_], $pfx) . "</p>" : "" } 1 .. $#$head) };
        return join "", map { my $c = $_; q{<div class="card"><p class="ct">} . inline($c->{row}[0], $pfx) . "</p>" . $lines->($c->{row}) . join("", map { q{<p class="more"></p>} . $lines->($_) } @{ $c->{extra} }) . "</div>\n" } @m;
    }
    my $h = '<table class="' . ($parts ? 'parts' : 'c' . @$head) . '"><thead><tr>' . join('', map { "<th$al[$_]>" . inline($head->[$_], $pfx) . '</th>' } 0 .. $#$head) . "</tr></thead><tbody>\n";
    for my $row (@r) { $h .= '<tr>' . join('', map { "<td" . ($al[$_] // '') . '>' . inline($row->[$_] // '', $pfx) . '</td>' } 0 .. $#$head) . "</tr>\n"; }
    return "$h</tbody></table>\n";
}
sub md2html {
    my ($md, $pfx, %o) = @_;
    $md =~ s/\{\{part:([\w.-]+?)(?:[|\s]\s*(\d+))?\}\}/"\x03$1:" . ($2 || 160) . "\x04"/ge;    # 先换成不含竖线的记号，免得拆表格时被切开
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
        if ($l =~ /^\s*\{\{fig:([\w.-]+?)(?:\|(\d+))?\}\}\s*$/) { $flush_p->(); $close_l->();
            my ($slug, $hint, $tier) = ($1, $2, $o{tier} // 0);
            if (is_wide($slug, $tier) && !$figdone{$slug}) {    # 宽图换横版页：把紧挨在前面的标题一起带到横版页上，免得标题单独落在上一页
                my $lead = "";
                while ($html =~ s{(<h[234] id="[^"]*">(?:(?!</h[234]>).)*</h[234]>\n)\z}{}s) { $lead = $1 . $lead }
                my $leadmm = $lead =~ /<h2/ ? 19 : $lead ne "" ? 8 : 0;
                $html .= qq{<div class="widepg">$lead} . fig_html($slug, $tier, $leadmm) . "</div>\n";
            } else { $html .= fig_html($slug, $tier, 0, $hint) }
            next }
        if ($l =~ /^(#{1,4})\s+(.*?)\s*$/) {
            $flush_p->(); $close_l->();
            my ($lv, $t) = (length $1, $2);
            next if $lv == 1;    # 文档大标题由章标题代替
            my $slug = gh_slug($t); my $k = $seen{$slug}++; $slug .= "-$k" if $k;
            my $id = "$pfx--$slug"; $ids{$id} = 1;
            my $mk = '';
            if ($lv == 2) { push @toc, [2, $id, $t]; $mk = qq{<span class="mk">[[T$#toc]]</span>} if $marker_on; }
            $html .= "<h$lv id=\"$id\">$mk" . inline($t, $pfx) . "</h$lv>\n"; next;    # 页码定位标记放在标题最前面：标题折行时放在末尾的标记可能落到页面外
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
    my $h = $A4 ? qq{<table class="papers"><thead><tr><th>论文</th><th>作者 · 发表</th><th>arXiv · 许可</th><th>收录的图</th></tr></thead><tbody>\n} : '';
    for my $id (@order) {
        my $f = $F{ $p{$id}[0] };
        push @hrefs, map { "fig-$_" } @{ $p{$id} };
        my $lic  = esc($f->{license}) . ($f->{license} =~ /ND/ ? '（禁止改画）' : '');
        my $figs = join('、', map { qq{<a href="#fig-$_">图&nbsp;$fignum{$_}</a>} } @{ $p{$id} });
        if ($A4) {
            $h .= '<tr><td>' . esc($f->{title}) . '</td><td>' . esc($f->{authors}) . '<br><b>' . esc($f->{venue}) . '</b></td>'
                . qq{<td><a href="https://arxiv.org/abs/$id">arXiv:$id</a><br>$lic</td><td>$figs</td></tr>\n};
            next;
        }
        $h .= '<div class="card"><p class="ct">' . esc($f->{title}) . '</p>'
            . '<p>' . esc($f->{authors}) . ' · <b>' . esc($f->{venue}) . '</b></p>'
            . qq{<p><a href="https://arxiv.org/abs/$id">arXiv:$id</a> · $lic</p>}
            . qq{<p><span class="ck">收录的图</span>$figs</p>}
            . "</div>\n";
    }
    $h .= "</tbody></table>\n" if $A4;
    return ($h, scalar @order);
}

# ---------- 组装整本书 ----------
my $CSS = <<'CSS';
@page { size: 90mm 160mm; margin: 9mm 6mm 11mm 6mm;
        @bottom-center { content: counter(page); font: 7pt "Microsoft YaHei", "Noto Sans CJK SC", sans-serif; color: #888; } }
@page wide { size: 160mm 90mm; margin: 6mm 7mm 9mm 7mm;
        @bottom-center { content: counter(page); font: 7pt "Microsoft YaHei", "Noto Sans CJK SC", sans-serif; color: #888; } }
@page cover { size: 90mm 160mm; margin: 0; @bottom-center { content: none; } }
html { font: 10pt/1.62 "Microsoft YaHei", "PingFang SC", "Noto Sans SC", "Noto Sans CJK SC", sans-serif; color: #1a1a1a; }
body { margin: 0; orphans: 2; widows: 2; }
a { color: #2E5C9A; text-decoration: none; }
p { margin: 5pt 0; text-align: left; }
b { font-weight: 700; }
code { font: 0.86em Consolas, "DejaVu Sans Mono", "Courier New", monospace; background: #F2F2F2; border-radius: 2pt; padding: 0 1.5pt; overflow-wrap: anywhere; }
pre { font: 7pt/1.4 Consolas, "DejaVu Sans Mono", monospace; background: #F5F5F5; padding: 5pt; white-space: pre-wrap; overflow-wrap: anywhere; }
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
p.warn, span.warn { color: #B85450; }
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
.kind { font-size: 7.4pt; line-height: 1.45; color: #2E5C9A; } .kind b { font-weight: 700; color: #6C8EBF; }
.src { font-size: 6.6pt; line-height: 1.4; color: #555; }
.pal { font: 5.6pt/1.5 Consolas, "DejaVu Sans Mono", monospace; color: #555; }
.sw { display: inline-flex; align-items: center; margin-right: 3.5pt; white-space: nowrap; }
.sw i { display: inline-block; width: 7pt; height: 7pt; border: 0.3pt solid #999; margin-right: 1.3pt; }
.hx { white-space: nowrap; } .hx i { display: inline-block; width: 0.8em; height: 0.8em; border: 0.3pt solid #888; margin-right: 1.5pt; vertical-align: -0.08em; }
.part { display: block; margin: 3pt 0 1pt; }
.part img { display: block; max-width: 100%; height: auto; box-sizing: border-box; border: 0.4pt solid #D9D9D9; padding: 1.5pt; background: #fff; }
.pc { display: block; margin-top: 1.5pt; font-size: 6pt; line-height: 1.4; color: #666; }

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

# A4 版在上面的基础上改写：页面、字号、图的排法（图左文右 / 图上文下）、表格、封面、两栏目录
my $CSS_A4 = <<'CSS';
@page { size: 210mm 297mm; margin: 17mm 17mm 16mm 17mm;
        @top-left  { content: "硬件结构图册"; font: 8pt "Microsoft YaHei", "Noto Sans CJK SC", sans-serif; color: #999; vertical-align: bottom; padding-bottom: 4mm; }
        @top-right { content: ""; font: 8pt "Microsoft YaHei", "Noto Sans CJK SC", sans-serif; color: #999; vertical-align: bottom; padding-bottom: 4mm; }
        @bottom-center { content: counter(page); font: 8.5pt "Microsoft YaHei", "Noto Sans CJK SC", sans-serif; color: #777; } }
@page cover { size: 210mm 297mm; margin: 0; @top-left { content: none; } @top-right { content: none; } @bottom-center { content: none; } }
html { font-size: 10.5pt; line-height: 1.68; }
p { margin: 6pt 0; } li { margin: 3pt 0; }
pre { font-size: 8pt; } blockquote { font-size: 9.5pt; }
h1 { font-size: 22pt; margin: 0 0 12pt; padding-bottom: 7pt; border-bottom: 1.2pt solid #6C8EBF; }
h1 .no { font-size: 10.5pt; }
h2 { font-size: 14pt; margin: 20pt 0 8pt; padding: 4pt 0 4pt 8pt; }
h3 { font-size: 11.5pt; margin: 13pt 0 5pt; }
h4 { font-size: 10.5pt; }
p.minitoc { font-size: 9pt; padding: 5pt 9pt; }
p.tip { font-size: 9.5pt; margin-top: 9pt; }

figure { margin: 12pt 0 15pt; }
figure img { max-height: none; }
figure.side { display: grid; grid-template-columns: var(--w) 1fr; column-gap: 5mm; align-items: start; }
figure.side .ft { margin-top: 0 !important; }
figure.stack > img { width: var(--w); margin: 0 auto; }
figure.stack figcaption { display: grid; grid-template-columns: 1fr 1fr; column-gap: 7mm; }
figure.ref > img { margin: 0 auto; max-height: none; }
figure.ref .ft { text-align: center; }
.ft { font-size: 10pt; line-height: 1.5; }
.exp { font-size: 9.5pt; line-height: 1.6; }
.kind { font-size: 8pt; }
.src { font-size: 7.4pt; line-height: 1.45; }
.pal { font-size: 6.4pt; }
.sw i { width: 7.5pt; height: 7.5pt; }
.part img { max-width: none; } .pc { font-size: 6.8pt; }

table { font-size: 8.8pt; line-height: 1.5; margin: 8pt 0 11pt; }
th, td { padding: 3pt 5pt; }
table.parts td:first-child { width: 23mm; }
table.parts td:nth-child(2) { width: 1%; }
table.c6 td:nth-child(1) { width: 16mm; } table.c6 td:nth-child(3) { width: 31mm; } table.c6 td:nth-child(4) { width: 27mm; }
table.c6 td:nth-child(5) { width: 29mm; } table.c6 td:nth-child(6) { width: 13mm; }
p:has(+ table) { break-after: avoid; }
table.papers { font-size: 8pt; } table.papers td:nth-child(3) { white-space: nowrap; } table.papers td:nth-child(4) { width: 30mm; } table.papers td:nth-child(4) a { white-space: nowrap; }
.sec-idx td:nth-child(1) { width: 31%; } .sec-idx td:nth-child(2) { width: 25%; } .sec-idx td:nth-child(3) { width: 13%; }
td a[href^="https://arxiv.org"] { white-space: nowrap; }

.cover { height: 297mm; padding: 72mm 28mm 0; }
.cover .bar { height: 5mm; margin-bottom: 17mm; }
.cover .t1 { font-size: 44pt; }
.cover .t2 { font-size: 17pt; margin-top: 10mm; }
.cover .t3 { font-size: 12pt; margin-top: 17mm; }
.cover .t4 { left: 28mm; right: 28mm; bottom: 26mm; font-size: 9pt; }
.toc .lines { column-count: 2; column-gap: 11mm; }
.toc .tg { break-inside: avoid; padding-bottom: 5pt; }
.toc .l1 { margin-top: 0; font-size: 10.5pt; } .toc .l2 { font-size: 9.2pt; } .toc .tl .pg { font-size: 8.6pt; }
CSS

sub build_html {
    my ($pages) = @_;    # undef = 第一遍（带页码定位标记）
    $marker_on = !defined $pages;
    %ids = (); @toc = (); @hrefs = (); %figdone = ();
    my ($body, $css) = ('', $CSS . ($A4 ? $CSS_A4 : ''));
    my $chapter = sub {
        my ($id, $no, $title, $content) = @_;
        $ids{$id} = 1; push @toc, [1, $id, ($no ? "$no　" : '') . $title];
        my $mk = $marker_on ? qq{<span class="mk">[[T$#toc]]</span>} : '';
        $css .= qq{\@page $id { \@top-right { content: "$no　$title"; } }\n} if $A4;    # 页眉右侧写当前章名
        return ($A4 ? qq{<section class="sec-$id" style="page:$id">} : '<section>') . qq{<h1 id="$id">$mk} . ($no ? qq{<span class="no">$no</span>} : '') . esc($title) . "</h1>\n";
    };
    for my $t (@TIER) {
        my ($n, $dir, $name) = @$t;
        (my $md = $notes{$n}) =~ s/本页/本章/g;
        my $head = $chapter->("ch$n", "第 $n 章", $name);
        $body .= $head . md2html($md, "ch$n", tier => $n) . "</section>\n";
    }
    $body .= $chapter->("ch$STYLE_CH", "第 $STYLE_CH 章", '结构图的画法与配色总结') . md2html(slurp("$root/STYLE.md"), "ch$STYLE_CH") . "</section>\n";
    $body .= $chapter->('idx', '附录 A', '值得学但未收录的经典图') . md2html(slurp("$root/INDEX_ONLY.md") =~ s/\n---\s*\n+## 这份清单怎么来的.*\z/\n/sr, "idx", cards => !$A4) . "</section>\n";
    my ($ph, $np) = papers_html();
    $body .= $chapter->('src', '附录 B', '论文与许可一览')
           . "<p>本书的 " . scalar(@Forder) . " 张图来自下面 $np 篇论文。会议 / 期刊信息取自作者在 arXiv 上填写的发表信息；原图号按 arXiv 版源码顺序推得，和正式出版版本可能差一两位。带“禁止改画”的是 ND 许可，只能原样使用。</p>\n$ph</section>\n";

    # 目录（每章一组；A4 版排成两栏）
    my $tocs = qq{<section class="toc"><h1 id="toc">目录</h1>\n<div class="lines">};
    for my $i (0 .. $#toc) {
        my ($lv, $id, $t) = @{ $toc[$i] };
        my $pg = defined $pages ? ($pages->{$i} // '') : '000';
        push @hrefs, $id;
        (my $plain = $t) =~ s/[`*]//g;
        $tocs .= ($i ? "</div>\n" : '') . '<div class="tg">' if $lv == 1;
        $tocs .= qq{<div class="tl l$lv"><a href="#$id"><span class="t">} . esc($plain) . qq{</span><span class="pg">$pg</span></a></div>\n};
    }
    $tocs .= "</div></div></section>\n";

    my $nfig = scalar @Forder;
    my $edition = $A4 ? 'A4 打印版' : '手机版';
    my $cover = <<"HTML";
<div class="cover">
  <div class="bar"><i style="background:#6C8EBF"></i><i style="background:#82B366"></i><i style="background:#D79B00"></i><i style="background:#D6B656"></i><i style="background:#B85450"></i><i style="background:#9673A6"></i></div>
  <div class="t1">硬件结构图册</div>
  <div class="t2">顶刊顶会论文里的<br>FPGA、ASIC 与加速器结构图，以及结果图<br>知识要点 · 画法 · 配色</div>
  <div class="t3">$nfig 张论文原图 · $np 篇论文 · 6 个层次<br>FPGA 组件 / ASIC 组件 / FPGA 运算结构<br>神经网络加速器 / 稀疏引擎与全展开图 / 结果图</div>
  <div class="t4">I_LOVE_HARDWARE · $edition<br>书中的图均为原论文作者所作，按各自的 Creative Commons 许可收录，出处见每张图的说明和附录 B。</div>
</div>
HTML
    my $howto = $A4 ? <<"HTML" : <<"HTML";
<h3>打印和阅读</h3>
<ul>
<li>页面是 A4 纵向，四周已经留了 16–17 mm 页边距，打印时缩放选“实际大小”（100%）。</li>
<li><b>建议彩色打印</b>：这些图里颜色有固定的含义（第 6 章的 6.13 节和第 7 章专门讲），黑白打印会丢掉这层信息。</li>
<li>不太宽的图排在左边，说明在右边；宽图排满版心，说明在图下分两栏。图都是矢量的，印出来小字也清楚。</li>
<li>页眉右侧是当前的章名，页脚是页码，目录里给的就是这个页码。</li>
<li>看电子版时，蓝色文字可以点击跳转；阅读器的“大纲 / 书签”里也有完整的章节目录。</li>
</ul>
HTML
<h3>在手机上怎么看</h3>
<ul>
<li>页面是按手机屏幕比例排的，竖屏连续滚动即可。</li>
<li><b>很宽的图单独排在横版页面上</b>，看到横版页时把手机横过来，图就是满屏的。</li>
<li>所有图都是矢量的，双指放大不会糊，图里的小字放大后都能看清。</li>
<li>目录和正文里的蓝色文字可以点击跳转；阅读器的“大纲 / 书签”里也有完整的章节目录。</li>
</ul>
HTML
    my $where = $A4 ? '旁边或下面' : '下面';
    my $preface = <<"HTML";
<section><h1 id="preface">怎么读这本图册</h1>
<h3>这是什么</h3>
<p>这本图册把 FPGA、ASIC 和各类加速器里常见的资源与结构，按“顶刊顶会论文里是怎么画的”整理成五章；第 6 章换一个角度，收的是同一批论文里的<b>结果图</b>：实验数据是用什么图型、什么配色画出来的；第 $STYLE_CH 章归纳结构图的画法和配色。全书 $nfig 张图<b>都是论文作者的原图</b>：从 arXiv 的论文源码包里取出矢量图，只做了格式转换，没有重画，也没有修改。（第 6 章里有 11 张图是作者用 pgfplots 直接画在论文源码里的，没有单独的图文件，是从论文 PDF 的页面上原样裁出来的。）</p>
<p>第 1 章开头的<a href="#ch1--10-先认识零件fpga-里有哪些资源">“先认识零件”</a>一节先把 LUT、触发器、进位链、BRAM、DSP 这些零件逐个认一遍，再看后面的整图。那一节表格里的零件小图是从书中的原图上裁下来的局部，同样没有重画或改动，每张小图下面注明了裁自哪张图。</p>
<h3>每张图${where}有什么</h3>
<ul>
<li><b>图号和标题</b>：如“图 3-1”，表示第 3 章第 1 张。</li>
<li><b>讲解</b>：这张图画的是什么，看的时候注意哪里。重点图在正文里另有“画法要点”。</li>
<li><b>出处</b>：作者、论文题目、会议或期刊、论文里的原图号、arXiv 链接、许可。</li>
<li><b>用色</b>：这张图实际用到的颜色和十六进制色值，可以直接抄去用。</li>
<li><b>图型、用途、工具</b>（只有第 6 章的结果图有）：这张图属于哪种图型、用来说明什么、是用什么软件导出的。</li>
</ul>
$howto<h3>关于来源和许可</h3>
<p>只收录了 Creative Commons 许可的论文，每张图沿用原论文的许可。标了“禁止改画”的图（ND 许可）只能原样使用，所以零件小图只从允许演绎的图里裁，ND 的图一律整张放。引用时请引用原论文。很多经典论文的图因为许可不允许再分发而没有收录，它们的出处和图号列在<a href="#idx">附录 A</a>。</p>
</section>
HTML
    push @hrefs, 'idx', 'ch1--10-先认识零件fpga-里有哪些资源'; $ids{$_} = 1 for qw(preface toc);

    # 核对书内链接：找不到目标的链接退化成普通文字
    my %bad = map { $_ => 1 } grep { !$ids{$_} } @hrefs;
    my $html = $cover . $preface . $tocs . $body;
    for my $b (keys %bad) { my $q = quotemeta $b; $html =~ s{<a href="#$q">(.*?)</a>}{$1}g; }
    my (%short, $k);
    for my $id (sort keys %ids) { $short{$id} = "s" . ++$k if $id =~ /--/; }
    $html =~ s{(id="|href="#)([^"]+)"}{ $1 . ($short{$2} // $2) . q{"} }ge;
    return (qq{<!DOCTYPE html>\n<html lang="zh-CN"><head><meta charset="utf-8"><title>硬件结构图册</title>\n<style>\n$css</style></head><body>\n$html</body></html>\n}, [ sort keys %bad ]);
}

# ---------- 打印成 PDF ----------
my ($browser) = grep { -e $_ } (
    '/c/Program Files/Google/Chrome/Application/chrome.exe',
    '/c/Program Files (x86)/Google/Chrome/Application/chrome.exe',
    '/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
    '/c/Program Files/Microsoft/Edge/Application/msedge.exe',
    '/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/usr/bin/chromium', '/usr/bin/chromium-browser', '/usr/bin/microsoft-edge',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
);
die "找不到 Chrome 或 Edge\n" unless $browser;
my $WIN = $browser =~ m{^/c/};    # Git Bash on Windows：浏览器要 Windows 写法的路径
sub winpath { my ($flag, $p) = @_; return $p unless $WIN; my $w = `cygpath $flag "$p"`; chomp $w; $w }
sub print_pdf {
    my ($html, $html_file, $pdf_file) = @_;
    open my $h, '>:encoding(UTF-8)', $html_file or die $!; print $h $html; close $h;
    unlink $pdf_file;
    (my $url = ($WIN ? 'file:///' : 'file://') . winpath('-m', $html_file)) =~ s/ /%20/g;
    system($browser, '--headless=new', '--disable-gpu', '--no-pdf-header-footer', '--generate-pdf-document-outline', ($WIN ? () : ('--no-sandbox')),
           '--disable-background-networking', '--disable-component-update', '--disable-sync', '--no-first-run', '--log-level=3',    # 只是把本地 HTML 打印成 PDF，不需要联网
           '--user-data-dir=' . winpath('-w', "$root/.cache/book_profile"),
           '--print-to-pdf=' . winpath('-w', $pdf_file), $url) == 0 or die "浏览器打印失败\n";
    die "没有生成 PDF\n" unless -s $pdf_file;
}
sub pdf_pages { my $txt = `pdftotext -enc UTF-8 "$_[0]" -`; utf8::decode($txt); return split /\f/, $txt, -1 }    # 每页的文字（末尾多一个空元素）

for my $ed (@todo) {
    $A4 = $ed eq 'a4';
    my ($html_file, $pdf_file) = map { "$out/$ED{$ed}{$_}" } qw(html pdf);
    print "== $ED{$ed}{name} ==\n";
    print "第一遍：排版并定位章节页码 …\n";
    my ($html1, $bad) = build_html(undef);
    print "  书内无法解析的链接（已退化为普通文字）：@$bad\n" if @$bad;
    print_pdf($html1, $html_file, $pdf_file);
    my (%page, $p);
    for my $pg (pdf_pages($pdf_file)) { $p++; while ($pg =~ /\[\[T(\d+)\]\]/g) { $page{$1} //= $p } }
    printf "  目录项 %d 个，定位到页码 %d 个\n", scalar(@toc), scalar(keys %page);

    print "第二遍：填入目录页码并生成最终 PDF …\n";
    my ($html2) = build_html(\%page);
    print_pdf($html2, $html_file, $pdf_file);
    printf "完成：%s  共 %d 页，%.1f MB\n", $pdf_file, scalar(pdf_pages($pdf_file)) - 1, (-s $pdf_file) / 1048576;
}
