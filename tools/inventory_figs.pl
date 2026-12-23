#!/usr/bin/perl
# 盘点论文 LaTeX 源码里的全部图：每个 \includegraphics（或一段 TikZ）一行，
# 带图号、所在章节、图题、子图题、版式参数，以及正文里引用这张图的句子。
# 用来挑结果图、统计“这些论文一共有多少张什么图”，也用来核对图号。
#
# 用法: perl tools/inventory_figs.pl [arXiv编号 ...]      （不给编号 = catalog/papers.txt 里的全部论文）
# 输出: .cache/inventory.tsv（不入库）
#   列: arxiv  key  fig  how  sub  env  kind  file  opts  section  label  caption  subcaption  used  context  float_figs
#     fig   图号。.cache/arxiv/<编号>/paper.pdf 存在时（arXiv 上编译好的 PDF），用图题文字到 PDF 里对出
#           真实的图号（how = pdf）；对不上或没有 PDF 时按源码里图题出现的顺序数（how = tex）
#     sub   子图序号 a、b、c …（一张图里有多个图文件时）
#     env   figure = 单栏浮动体，figure* = 通栏浮动体
#     float_figs  这个浮动体里一共有几张带图题的图。figure* 里只有一张图才是真正的通栏图；
#                 有的论文把两三张小图用 minipage 并排塞进一个 figure*，每张其实只有一栏宽
#     kind  VEC 矢量文件 / RAS 位图 / TIKZ 源码内绘制（PGF = 用 pgfplots 画的数据图）/ ??? 找不到文件
#     used  这个文件已经收进图库时，写它的 slug
#
# 源码里被 \iffalse、\if0、comment 环境关掉的内容不算；\newif 定义的开关按源码里最后一次赋值取值。
use strict;
use warnings;
use utf8;
use File::Find;
use File::Basename;
use Cwd 'abs_path';

binmode(STDOUT, ':encoding(UTF-8)'); binmode(STDERR, ':encoding(UTF-8)');
my $root = abs_path(dirname($0) . "/..");

sub rows {
    my $f = shift; my @r;
    open my $h, '<:encoding(UTF-8)', $f or die "$f: $!";
    while (<$h>) { chomp; s/\r$//; next if /^\s*(#|$)/; push @r, [ map { s/^\s+|\s+$//gr } split /\|/ ]; }
    close $h; @r
}
my %key  = map { $_->[0] => $_->[1] } rows("$root/catalog/papers.txt");
my @ids  = @ARGV ? @ARGV : map { $_->[0] } rows("$root/catalog/papers.txt");
my %used;    # "编号|文件" -> slug
for my $f (rows("$root/catalog/figures.txt")) { (my $file = $f->[3]) =~ s/#.*//; $used{"$f->[2]|$file"} //= $f->[1]; }

sub balanced {    # $s 中 $p 处的开括号起，返回 (括号内的内容, 闭括号之后的位置)
    my ($s, $p, $open, $close) = @_;
    $open //= '{'; $close //= '}';
    my ($d, $i) = (0, $p);
    for (; $i < length $s; $i++) {
        my $c = substr($s, $i, 1);
        if ($c eq '\\') { $i++; next }
        $d++ if $c eq $open;
        if ($c eq $close) { $d--; last if $d == 0 }
    }
    return (substr($s, $p + 1, $i - $p - 1), $i + 1);
}
sub detex {    # 把 LaTeX 标记粗略还原成可读文字
    my $s = shift // '';
    $s =~ s/\\label\s*\{[^}]*\}//g;
    $s =~ s/\\(?:cite[a-z]*|footnote|vspace\*?|hspace\*?)\s*(?:\[[^\]]*\])?\s*\{[^}]*\}//g;
    $s =~ s/\\(?:auto|c|C|eq|page|sub)?ref\s*\{[^}]*\}/#/g;
    1 while $s =~ s/\\(?:textbf|textit|emph|texttt|textsc|textrm|textsf|mathrm|mathbf|mathit|mathcal|underline|text|mbox|hbox|uline|bm|boldsymbol)\s*\{([^{}]*)\}/$1/g;
    $s =~ s/\\(?:times)\b/×/g; $s =~ s/\\(?:sim)\b/~/g; $s =~ s/\\%/%/g; $s =~ s/\\&/&/g; $s =~ s/\\_/_/g; $s =~ s/\\#/#/g; $s =~ s/\\\$/USD/g;
    $s =~ s/\\(?:small|footnotesize|scriptsize|tiny|normalsize|large|centering|bf|it|em|rm|sf|tt|noindent|protect|xspace|,|;|!|quad|qquad| )//g;
    $s =~ s/\\([A-Za-z]+)\s*/$1 /g;
    $s =~ s/[{}\$]//g; $s =~ s/~/ /g; $s =~ s/``|''/"/g;
    $s =~ s/\s+/ /g; $s =~ s/^ | $//g;
    return $s;
}
sub strip_conditionals {    # 去掉 \iffalse / \if0 / 取值为假的 \newif 开关所包住的内容（支持嵌套和 \else）
    my $s = shift;
    my %flag;    # \newif 开关的取值
    $flag{$1} //= 0 while $s =~ /\\newif\s*\\if([A-Za-z@]+)/g;
    for my $n (keys %flag) { my $v = 0; $v = ($1 eq 'true' ? 1 : 0) while $s =~ /\\\Q$n\E(true|false)(?![A-Za-z@])/g; $flag{$n} = $v; }
    my $prim = qr/x|num|dim|case|odd|cat|defined|csname|mmode|hmode|vmode|inner|void|hbox|vbox|eof|pdf|xetex|luatex|fontchar|incsname|pdfprimitive|pdfabsnum|pdfabsdim/;
    my ($out, $last, @st) = ('', 0);    # 栈元素: [这一层取哪个分支(1=if 分支, 0=else 分支, -1=都保留), 当前在哪个分支(1/0)]
    my $live = sub { for my $f (@st) { return 0 if $f->[0] >= 0 && $f->[0] != $f->[1] } 1 };
    while ($s =~ /\\(if[A-Za-z@]*|else|fi|newif\s*\\if[A-Za-z@]+)(?![A-Za-z@])/g) {
        my ($tok, $a, $b) = ($1, $-[0], $+[0]);
        next if $tok =~ /^newif/;
        if ($tok =~ /^if(.*)$/) {
            my $n = $1; my $val;
            if    ($n eq 'false')                      { $val = 0 }
            elsif ($n eq 'true')                       { $val = 1 }
            elsif ($n eq '')                           { my $nx = substr($s, $b, 2); $val = $nx =~ /^0/ ? 0 : $nx =~ /^(11|00)/ ? 1 : -1; }    # \if0 … \fi
            elsif (exists $flag{$n})                   { $val = $flag{$n} }
            elsif ($n =~ /^(?:$prim)$/)                { $val = -1 }
            else                                       { next }    # \iff、\ifthenelse 之类不是条件原语
            $out .= substr($s, $last, $a - $last) if $live->(); $last = $b;
            push @st, [ $val, 1 ];
        } elsif (@st) {
            $out .= substr($s, $last, $a - $last) if $live->(); $last = $b;
            if ($tok eq 'else') { $st[-1][1] = 0 } else { pop @st }
        }
    }
    $out .= substr($s, $last) if $live->();
    return $out;
}
sub expand_fig_macros {    # 有的论文把整个 figure 环境包成自定义命令（\newcommand{\makefig}[3]{\begin{figure}…}）：先把这种命令的调用展开
    my $s = shift;
    my @defs;
    while ($s =~ /\\(?:re)?newcommand\*?\s*\{?\s*\\([A-Za-z@]+)\s*\}?\s*(?:\[(\d)\])?\s*(?:\[([^\]]*)\])?\s*\{/g) {
        my ($a, $name, $n, $def) = ($-[0], $1, $2 // 0, $3);
        my ($body, $end) = balanced($s, $+[0] - 1);
        next unless $body =~ /\\begin\{figure/;
        push @defs, { name => $name, def => $def, body => $body, a => $a, b => $end };
        pos($s) = $end;
    }
    for my $d (sort { $b->{a} <=> $a->{a} } @defs) { substr($s, $d->{a}, $d->{b} - $d->{a}) = '' }
    for my $d (@defs) {
        my ($maxk) = sort { $b <=> $a } ($d->{body} =~ /#(\d)/g, 0);    # 只取命令体里真正用到的参数个数
        my ($out, $last) = ('', 0);
        while ($s =~ /\\\Q$d->{name}\E(?![A-Za-z@])/g) {
            my ($a, $p) = ($-[0], $+[0]);
            my @arg;
            if (defined $d->{def}) {
                if (substr($s, $p) =~ /^\s*\[/) { $p += $+[0] - 1; (my $v, $p) = balanced($s, $p, '[', ']'); push @arg, $v } else { push @arg, $d->{def} }
            }
            while (@arg < $maxk && substr($s, $p) =~ /^\s*\{/) { $p += $+[0] - 1; (my $v, $p) = balanced($s, $p); push @arg, $v }
            next if @arg < $maxk;
            (my $b = $d->{body}) =~ s/#(\d)/$arg[$1 - 1] \/\/ ''/ge;
            $out .= substr($s, $last, $a - $last) . $b; $last = $p; pos($s) = $p;
        }
        $s = $out . substr($s, $last);
    }
    return $s;
}
sub grams { my $s = lc(shift // ''); $s =~ s/[^a-z0-9]//g; $s = substr($s, 0, 90); my %g; $g{ substr($s, $_, 4) } = 1 for 0 .. length($s) - 4; return \%g }
sub sim   { my ($a, $b) = @_; my $n = keys %$a or return 0; my $i = grep { $b->{$_} } keys %$a; return $i / $n }

my (@out, %stat, %howstat);
for my $id (@ids) {
    my $src = "$root/.cache/arxiv/$id/src";
    unless (-d $src) { print STDERR "$id: 没有源码缓存（先运行 bash tools/fetch_arxiv.sh $id）\n"; next }
    my (@tex, %files);
    find({ no_chdir => 1, wanted => sub {
        return unless -f $File::Find::name;
        (my $rel = $File::Find::name) =~ s{^\Q$src\E/}{};
        push @tex, $rel if $rel =~ /\.tex$/i;
        $files{$rel} = 1;
    } }, $src);
    my $slurp = sub {
        my $f = shift; open my $h, '<:raw', "$src/$f" or return '';
        local $/; my $s = <$h>; close $h;
        utf8::decode($s);
        $s =~ s/\r//g;
        $s =~ s/(?<!\\)%.*$//mg;                                   # 注释
        $s =~ s/\\begin\{comment\}.*?\\end\{comment\}//sg;        # comment 环境
        return $s;
    };
    my ($main) = sort { -s "$src/$b" <=> -s "$src/$a" } grep { $slurp->($_) =~ /\\documentclass/ } @tex;
    $main //= (sort { -s "$src/$b" <=> -s "$src/$a" } @tex)[0];
    unless ($main) { print STDERR "$id: 没有 .tex（可能只有 PDF）\n"; next }

    my %visiting;
    my $expand; $expand = sub {
        my ($f, $depth) = @_;
        return '' if $depth > 8 || $visiting{$f}++;
        my $s = $slurp->($f);
        my $dir = dirname($f); $dir = '' if $dir eq '.';
        my $inc = sub {
            my $n = shift; $n =~ s/^\s+|\s+$//g;
            my ($hit) = grep { $files{$_} } ($n, "$n.tex", ($dir ? ("$dir/$n", "$dir/$n.tex") : ()));
            return defined $hit && $hit =~ /\.tex$/i ? $expand->($hit, $depth + 1) : '';
        };
        $s =~ s/\\(?:input|include|subfile)\s*\{([^}]+)\}/$inc->($1)/ge;
        return $s;
    };
    my $doc = strip_conditionals(expand_fig_macros($expand->($main, 0)));
    my @gpath = ('');
    if ($doc =~ /\\graphicspath\s*\{((?:\s*\{[^}]*\}\s*)+)\}/) { push @gpath, $1 =~ /\{([^}]*)\}/g; }
    s{^\./}{} for @gpath;
    $doc =~ s/\A.*?\\begin\{document\}//s;        # 导言区里的宏定义不算
    $doc =~ s/\\end\{document\}.*\z//s;
    1 while $doc =~ s/\\[vh]?phantom\s*\{[^{}]*\}//g;    # 占位用的 \vphantom{\includegraphics…}

    my $resolve = sub {
        my $n = shift; $n =~ s/^\s+|\s+$//g; $n =~ s{^\./}{};
        for my $g (@gpath) {
            for my $ext ('', '.pdf', '.eps', '.svg', '.png', '.jpg', '.jpeg', '.PDF', '.PNG', '.JPG') {
                my $c = "$g$n$ext"; $c =~ s{//+}{/}g;
                return $c if $files{$c};
            }
        }
        my $b = basename($n);
        my ($hit) = sort grep { m{(^|/)\Q$b\E(\.\w+)?$} } keys %files;
        return $hit;
    };
    my $kind = sub {
        my $f = shift // return '???';
        return 'VEC' if $f =~ /\.(pdf|eps|ps|svg)$/i;
        return 'RAS' if $f =~ /\.(png|jpe?g|gif|bmp|tiff?)$/i;
        return '???';
    };

    # 正文（去掉全部浮动体之后）里引用某个标签的句子
    (my $prose = $doc) =~ s/\\begin\{(figure\*?|table\*?|wrapfigure|teaserfigure|algorithm\*?|lstlisting)\}.*?\\end\{\1\}/ /sg;
    my $context = sub {
        my @lab = grep { defined && length } @_;
        my @hit;
        for my $l (@lab) {
            my $q = quotemeta $l;
            while ($prose =~ /\\(?:auto|c|C|sub|eq)?ref\s*\{[^}]*(?<![\w:.-])$q(?![\w:.-])[^}]*\}/g) {
                my $p = $-[0];
                my $a = $p - 260; $a = 0 if $a < 0;
                my $seg = substr($prose, $a, 620);
                $seg =~ s/^.*?[.!?]\s+(?=[A-Z\\])//s if $a > 0;    # 从句首开始
                push @hit, detex($seg);
                last if @hit >= 2;
            }
            last if @hit >= 2;
        }
        return join(' ⟫ ', map { substr($_, 0, 420) } @hit);
    };

    my @sec;    # [位置, 章节名]
    while ($doc =~ /\\section\*?\s*(?:\[[^\]]*\])?\s*\{/g) { my ($t) = balanced($doc, $+[0] - 1); push @sec, [ $-[0], detex($t) ]; }
    my $app = $doc =~ /\\appendix\b/ ? $-[0] : -1;

    my ($n, @fig) = (0);    # @fig: 每个主图题一项
    while ($doc =~ /\\begin\{(figure\*?|wrapfigure|teaserfigure)\}(.*?)\\end\{\1\}/sg) {
        my ($env, $body, $pos) = ($1, $2, $-[0]);
        my ($section) = map { $_->[1] } grep { $_->[0] < $pos } reverse @sec;
        $section //= '';
        $section = "[附录] $section" if $app >= 0 && $pos > $app;

        # 子图范围: subfigure 环境、\subfloat / \subfigure / \subcaptionbox 命令
        my @sub;    # { a, b, cap, label }
        while ($body =~ /\\begin\{(subfigure\*?|subcaptionblock|subtable)\}/g) {
            my ($a, $e) = ($-[0], $1);
            my $b = index($body, "\\end{$e}", $a); $b = length $body if $b < 0;
            my $blk = substr($body, $a, $b - $a);
            my $cap = $blk =~ /\\(?:sub)?caption\s*(?:\[[^\]]*\])?\s*\{/ ? (balanced($blk, $+[0] - 1))[0] : '';
            my ($lab) = $blk =~ /\\label\s*\{([^}]+)\}/;
            push @sub, { a => $a, b => $b, cap => $cap, label => $lab };
        }
        while ($body =~ /\\(subfloat|subfigure|subcaptionbox)\b\*?\s*(?=[\[{])/g) {
            my ($a, $cmd, $p) = ($-[0], $1, $+[0]);
            next if grep { $a >= $_->{a} && $a < $_->{b} } @sub;
            my ($cap, $content) = ('', '');
            if ($cmd eq 'subcaptionbox') {
                next unless substr($body, $p, 1) eq '{';
                ($cap, $p) = balanced($body, $p);
                while (substr($body, $p) =~ /^\s*\[/) { $p += $+[0] - 1; (undef, $p) = balanced($body, $p, '[', ']'); }
            } else {
                while (substr($body, $p) =~ /^\s*\[/) { $p += $+[0] - 1; ($cap, $p) = balanced($body, $p, '[', ']'); }
            }
            next unless substr($body, $p) =~ /^\s*\{/;
            $p += $+[0] - 1;
            ($content, my $q) = balanced($body, $p);
            my ($lab) = "$cap $content" =~ /\\label\s*\{([^}]+)\}/;
            push @sub, { a => $a, b => $q, cap => $cap, label => $lab };
            pos($body) = $q;
        }
        @sub = sort { $a->{a} <=> $b->{a} } @sub;
        my $in_sub = sub { my $p = shift; for my $s (@sub) { return $s if $p >= $s->{a} && $p < $s->{b} } return undef };

        # 浮动体里用 minipage 并排放的几块；\captionsetup{type=table} 之后的图题是表题
        my @mp;
        while ($body =~ /\\begin\{minipage\}/g) { my $a = $-[0]; my $b = index($body, '\\end{minipage}', $a); $b = length $body if $b < 0; push @mp, [ $a, $b ]; }
        my $block_of = sub { my $p = shift; for my $m (@mp) { return $m if $p >= $m->[0] && $p < $m->[1] } return [ 0, length $body ] };

        # 主图题：不在子图范围里的 \caption / \captionof{figure}；每个主图题算一张图
        my @cap;    # { pos, text, label, no }
        while ($body =~ /\\caption(?:of\s*\{\s*(\w+)\s*\})?(?![A-Za-z])\s*(?:\[[^\]]*\])?\s*\{/g) {
            my ($p, $type) = ($-[0], $1); next if $in_sub->($p);
            my ($t, $q) = balanced($body, $+[0] - 1);
            my $blk = $block_of->($p);
            $type //= substr($body, $blk->[0], $p - $blk->[0]) =~ /\\captionsetup\s*\{[^}]*type\s*=\s*(\w+)/ ? $1 : 'figure';
            next unless $type eq 'figure';
            my ($lab) = $t =~ /\\label\s*\{([^}]+)\}/;
            ($lab) = substr($body, $q, 200) =~ /^\s*\\label\s*\{([^}]+)\}/ unless defined $lab;
            push @cap, { pos => $p, text => $t, label => $lab, no => ++$n, blk => $blk };
        }
        unless (@cap) {    # 没有图题的浮动体：不占图号
            my ($lab) = $body =~ /\\label\s*\{([^}]+)\}/;
            push @cap, { pos => length $body, text => '', label => $lab, no => 0, blk => [ 0, length $body ] };
        }
        if (@cap == 1 && !defined $cap[0]{label}) {    # 标签写在图题外
            my $t = $body; for my $s (reverse @sub) { substr($t, $s->{a}, $s->{b} - $s->{a}) = ' ' x ($s->{b} - $s->{a}); }
            ($cap[0]{label}) = $t =~ /\\label\s*\{([^}]+)\}/;
        }

        # 图文件
        my @g;    # { pos, file, opts, kind }
        while ($body =~ /\\includegraphics\*?\s*(?:\[([^\]]*)\])?\s*\{([^}]+)\}/g) {
            my ($o, $file, $p) = ($1 // '', $2, $-[0]);
            my $f = $resolve->($file);
            $o =~ s/\s*([,=])\s*/$1/g; $o =~ s/\s+/ /g; $o =~ s/^ | $//g;
            push @g, { pos => $p, file => ($f // "($file)"), kind => $kind->($f), opts => $o };
        }
        while ($body =~ /\\(?:includesvg|epsfig|psfig)\s*(?:\[[^\]]*\])?\s*\{([^}]+)\}/g) {
            my $f = $resolve->($1); push @g, { pos => $-[0], file => ($f // "($1)"), kind => $kind->($f), opts => '' };
        }
        while ($body =~ /\\begin\{(tikzpicture|circuitikz)\}/g) {
            my $a = $-[0]; my $b = index($body, "\\end{$1}", $a); $b = length $body if $b < 0;
            my $blk = substr($body, $a, $b - $a);
            push @g, { pos => $a, file => '-', kind => ($blk =~ /\\begin\{(?:axis|semilogyaxis|semilogxaxis|loglogaxis|groupplot|polaraxis)\}|\\addplot/ ? 'PGF' : 'TIKZ'), opts => '' };
            pos($body) = $b;
        }
        @g = sort { $a->{pos} <=> $b->{pos} } @g;
        # 表格和图并排放在一个浮动体里时，只留属于图题那一块的内容
        push @g, { pos => 0, file => '-', kind => '???', opts => '' } unless @g;

        # 把图文件分给图题：只有一个图题时全归它；多个图题时先看在不在同一个 minipage 里，再归“它后面最近的那个图题”
        for my $c (@cap) { $c->{g} = [] }
        for my $g (@g) {
            my ($c) = @cap == 1 ? @cap : grep { @mp && $g->{pos} >= $_->{blk}[0] && $g->{pos} < $_->{blk}[1] && $_->{blk}[1] - $_->{blk}[0] < length $body } @cap;
            ($c) = grep { $_->{pos} > $g->{pos} } @cap unless $c;
            $c //= $cap[-1];
            push @{ $c->{g} }, $g;
        }
        for my $c (@cap) {
            $c->{env} = $env; $c->{section} = $section; $c->{in_sub} = $in_sub; $c->{nfloat} = scalar(grep { $_->{no} } @cap) || 1;
            $c->{g} = [ { pos => 0, file => '-', kind => '???', opts => '' } ] unless @{ $c->{g} };
            push @fig, $c;
        }
    }

    # 用 arXiv 上编译好的 PDF 核对图号：在 PDF 文字里找 “Fig. N: 图题开头”，和源码里的图题比对
    my $pdf = "$root/.cache/arxiv/$id/paper.pdf";
    my $npdf = 0;
    if (-s $pdf && open my $p, '-|', 'pdftotext', '-enc', 'UTF-8', $pdf, '-') {
        my $txt = do { local $/; <$p> } // ''; close $p; utf8::decode($txt);
        $txt =~ s/\x{AD}//g; $txt =~ s/-\n(?=[a-z])//g; $txt =~ s/\s+/ /g;
        $txt =~ s/\x{FB01}/fi/g; $txt =~ s/\x{FB02}/fl/g; $txt =~ s/\x{FB00}/ff/g; $txt =~ s/\x{FB03}/ffi/g; $txt =~ s/\x{FB04}/ffl/g;
        my @cand;    # [图号, 图题开头的 4-gram]
        while ($txt =~ /\b(?:Fig\.|Figure|FIGURE|Fig)\s*(\d{1,2})\s*[:.]\s*/g) { push @cand, [ $1, grams(substr($txt, $+[0], 200)) ]; }
        for my $c (@fig) {
            next unless $c->{no};
            my $g = grams(detex($c->{text}));
            next unless keys(%$g) >= 8;
            my ($best, $bs, $second) = (undef, 0, 0);
            for my $k (@cand) { my $s = sim($g, $k->[1]); if ($s > $bs) { $second = $bs if !defined $best || $k->[0] != $best; ($best, $bs) = ($k->[0], $s) } elsif ($s > $second && $k->[0] != $best) { $second = $s } }
            if (defined $best && $bs >= 0.45 && $bs - $second >= 0.15) { $c->{pdfno} = $best; }
        }
        # 图号必须随源码顺序递增：留下最长的递增子序列，其余的匹配多半是把图内文字当成了图题，丢掉
        my @m = grep { defined $_->{pdfno} } @fig;
        my (@len, @prev);
        for my $i (0 .. $#m) {
            $len[$i] = 1; $prev[$i] = -1;
            for my $j (0 .. $i - 1) { if ($m[$j]{pdfno} < $m[$i]{pdfno} && $len[$j] + 1 > $len[$i]) { $len[$i] = $len[$j] + 1; $prev[$i] = $j } }
        }
        my ($end) = sort { $len[$b] <=> $len[$a] } 0 .. $#m;
        my %keep; for (my $i = $end // -1; $i >= 0; $i = $prev[$i]) { $keep{$i} = 1 }
        for my $i (0 .. $#m) { delete $m[$i]{pdfno} unless $keep{$i} }
        $npdf = keys %keep;
    }

    my $nrow = 0;
    for my $c (@fig) {
        my @gg = @{ $c->{g} };
        my $letter = 'a';
        my $no  = $c->{pdfno} // ($c->{no} || '?');
        my $how = defined $c->{pdfno} ? 'pdf' : 'tex';
        $howstat{$how}++;
        for my $g (@gg) {
            my $s = $c->{in_sub}->($g->{pos});
            my $sub = @gg > 1 ? $letter++ : '';
            my @lab = grep { defined } ($s ? $s->{label} : undef), $c->{label};
            push @out, join("\t", $id, $key{$id} // '', $no, $how, $sub, $c->{env}, $g->{kind}, $g->{file}, $g->{opts}, $c->{section},
                join(',', @lab), detex($c->{text}), ($s ? detex($s->{cap}) : ''), ($used{"$id|$g->{file}"} // ''), $context->(@lab), $c->{nfloat});
            $stat{ $g->{kind} }++; $nrow++;
        }
    }
    my @diff = map { "$_->{no}→$_->{pdfno}" } grep { defined $_->{pdfno} && $_->{pdfno} != $_->{no} } @fig;
    printf STDERR "%-11s %-20s %3d 张图 / %3d 个图文件，%2d 张在 PDF 里对上图号%s\n", $id, $key{$id} // '', $n, $nrow, $npdf,
        (@diff ? "   源码顺序与 PDF 不一致: @diff" : '');
}

# 每篇论文一共多少张图：写进 catalog/（只是计数，可以入库），第 6 层的统计表要用
if (!@ARGV) {
    my (%pf, @porder);
    for my $l (@out) {
        my @f = split /\t/, $l, -1;
        push @porder, $f[0] unless $pf{ $f[0] };
        my $p = $pf{ $f[0] } //= { key => $f[1], fig => {}, files => 0, kind => {} };
        $p->{fig}{ $f[2] } = 1 if $f[2] ne '?';
        $p->{files}++ if $f[6] eq 'VEC' || $f[6] eq 'RAS';
        $p->{kind}{ $f[6] eq 'PGF' || $f[6] eq 'TIKZ' ? 'tex' : $f[6] }++;
    }
    open my $c, '>:encoding(UTF-8)', "$root/catalog/paper_figures.tsv" or die $!;
    print $c "# 每篇论文的图数（tools/inventory_figs.pl 从 arXiv 源码解析得到；图号用编译好的 PDF 核对过）\n";
    print $c "# figures = 按图号数的图数；files = 图文件个数；vector / bitmap = 其中矢量、位图文件；in_source = 直接画在 LaTeX 源码里的（pgfplots / TikZ）\n";
    print $c join("\t", qw(arxiv key figures files vector bitmap in_source)), "\n";
    for my $id (@porder) {
        my $p = $pf{$id};
        print $c join("\t", $id, $p->{key}, scalar(keys %{ $p->{fig} }), $p->{files}, $p->{kind}{VEC} // 0, $p->{kind}{RAS} // 0, $p->{kind}{tex} // 0), "\n";
    }
    close $c;
}

# 结果图清单里的“单栏 / 通栏”一列也由这里刷新：figure* 里只有一张图的才算通栏
if (!@ARGV && -e "$root/catalog/result_figures.tsv") {
    my (%byfile, %byfig);
    for my $l (@out) {
        my @f = split /\t/, $l, -1;
        my $lay = ($f[5] =~ /\*$/ && $f[-1] == 1) ? '通栏' : '单栏';
        $byfile{"$f[0]|$f[7]"} //= $lay; $byfig{"$f[0]|$f[2]"} //= $lay;
    }
    open my $r, '<:encoding(UTF-8)', "$root/catalog/result_figures.tsv" or die $!;
    my (@lines, @col, $n);
    while (<$r>) {
        chomp; s/\r$//;
        if (/^\s*(#|$)/) { push @lines, $_; next }
        my @v = split /\t/, $_, -1;
        if (!@col) { @col = @v; push @lines, $_; next }
        my %c; @c{@col} = (0 .. $#col);
        my $lay = $byfile{"$v[$c{arxiv}]|$v[$c{file}]"} // $byfig{"$v[$c{arxiv}]|$v[$c{fig}]"};
        if (defined $lay && $v[ $c{layout} ] ne $lay) { $v[ $c{layout} ] = $lay; $n++ }
        push @lines, join("\t", @v);
    }
    close $r;
    open my $w, '>:encoding(UTF-8)', "$root/catalog/result_figures.tsv" or die $!; print $w "$_\n" for @lines; close $w;
    print STDERR "catalog/result_figures.tsv: 更新了 $n 行的版面\n" if $n;
}

open my $o, '>:encoding(UTF-8)', "$root/.cache/inventory.tsv" or die $!;
print $o join("\t", qw(arxiv key fig how sub env kind file opts section label caption subcaption used context float_figs)), "\n";
print $o "$_\n" for @out;
close $o;
print STDERR "\n共 ", scalar(@out), " 行：", join('，', map { "$_ × $stat{$_}" } sort { $stat{$b} <=> $stat{$a} } keys %stat),
    "；图号来源：", join('，', map { "$_ × $howstat{$_}" } sort keys %howstat), "\n-> .cache/inventory.tsv\n";
