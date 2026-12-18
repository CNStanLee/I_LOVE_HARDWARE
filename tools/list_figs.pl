#!/usr/bin/perl
# 解析论文 LaTeX 源码，按出现顺序列出每个 figure 的编号、图文件和图题。
# 用法: perl tools/list_figs.pl <arXiv编号> [图题最大字符数]
# 输出: Fig序号 <TAB> 类型 <TAB> 文件(相对 src/) <TAB> 图题
#   类型: VEC = 矢量(pdf/eps/svg)  RAS = 位图  TIKZ = 源码内绘制  ??? = 找不到文件
use strict;
use warnings;
use File::Find;
use File::Basename;
use Cwd 'abs_path';

my ($id, $maxcap) = @ARGV;
die "usage: $0 <arxiv-id> [caption-chars]\n" unless $id;
$maxcap ||= 160;
my $root = abs_path(dirname($0) . "/..");
my $src  = "$root/.cache/arxiv/$id/src";
die "no source at $src (run tools/fetch_arxiv.sh $id first)\n" unless -d $src;

my (@tex, %files);
find(sub {
    return unless -f $_;
    my $rel = $File::Find::name; $rel =~ s{^\Q$src\E/}{};
    push @tex, $rel if /\.tex$/i;
    $files{$rel} = 1;
}, $src);

sub slurp { my $f = shift; open my $h, '<', "$src/$f" or return ''; local $/; my $s = <$h>; close $h; $s =~ s/(?<!\\)%.*$//mg; $s }

# 主文件: 含 \documentclass 的；多个时取最大的
my ($main) = sort { -s "$src/$b" <=> -s "$src/$a" } grep { slurp($_) =~ /\\documentclass/ } @tex;
$main //= (sort { -s "$src/$b" <=> -s "$src/$a" } @tex)[0];
die "no .tex found\n" unless $main;

my %visiting;
sub expand {
    my ($f, $depth) = @_;
    return '' if $depth > 8 || $visiting{$f}++;
    my $s = slurp($f);
    my $dir = dirname($f); $dir = '' if $dir eq '.';
    $s =~ s/\\(?:input|include|subfile)\s*\{([^}]+)\}/inc_one($1, $dir, $depth)/ge;
    return $s;
}
sub inc_one {
    my ($n, $dir, $depth) = @_;
    $n =~ s/^\s+|\s+$//g;
    my ($hit) = grep { $files{$_} } ("$n", "$n.tex", ($dir ? ("$dir/$n", "$dir/$n.tex") : ()));
    return defined $hit && $hit =~ /\.tex$/i ? expand($hit, $depth + 1) : '';
}
my $doc = expand($main, 0);

my @gpath = ('');
if ($doc =~ /\\graphicspath\s*\{((?:\s*\{[^}]*\}\s*)+)\}/) { push @gpath, $1 =~ /\{([^}]*)\}/g; }
s{^\./}{} for @gpath;

sub balanced {    # 取 $s 中 pos 处 '{' 起的配对花括号内容
    my ($s, $p) = @_;
    my ($d, $i) = (0, $p);
    for (; $i < length $s; $i++) {
        my $c = substr($s, $i, 1);
        if ($c eq '\\') { $i++; next }
        $d++ if $c eq '{';
        if ($c eq '}') { $d--; last if $d == 0 }
    }
    return substr($s, $p + 1, $i - $p - 1);
}
sub resolve {
    my $n = shift; $n =~ s/^\s+|\s+$//g; $n =~ s{^\./}{};
    for my $g (@gpath) {
        for my $ext ('', '.pdf', '.eps', '.svg', '.png', '.jpg', '.jpeg', '.PDF', '.PNG') {
            my $c = "$g$n$ext"; $c =~ s{//+}{/}g;
            return $c if $files{$c};
        }
    }
    # 退而求其次：按文件名匹配
    my $b = basename($n);
    my ($hit) = sort grep { m{(^|/)\Q$b\E(\.\w+)?$} } keys %files;
    return $hit;
}
sub kind {
    my $f = shift // return '???';
    return 'VEC' if $f =~ /\.(pdf|eps|ps|svg)$/i;
    return 'RAS' if $f =~ /\.(png|jpe?g|gif|bmp|tiff?)$/i;
    return '???';
}

print "# $id  main=$main\n";
my $n = 0;
while ($doc =~ /\\begin\{(figure\*?|wrapfigure|teaserfigure)\}(.*?)\\end\{\1\}/sg) {
    my $body = $2; $n++;
    my $cap = '';
    if ($body =~ /\\caption\s*(?:\[[^\]]*\])?\s*\{/) { $cap = balanced($body, $+[0] - 1); }
    $cap =~ s/\\label\{[^}]*\}//g; $cap =~ s/\s+/ /g; $cap =~ s/^ | $//g;
    $cap = substr($cap, 0, $maxcap);
    my (@inc, %opt);
    while ($body =~ /\\includegraphics\*?\s*(?:\[([^\]]*)\])?\s*\{([^}]+)\}/g) {
        my ($o, $file) = ($1 // "", $2);
        push @inc, $file;
        $opt{$file} = join(",", $o =~ /((?:trim|viewport|bb|page)\s*=\s*\{?[^,\]}]*\}?)/g);
    }
    push @inc, $body =~ /\\(?:includesvg|epsfig|psfig)\s*(?:\[[^\]]*\])?\s*\{([^}]+)\}/g;
    if (!@inc) {
        my $k = $body =~ /\\begin\{tikzpicture\}|\\tikz\b|\\begin\{circuitikz\}/ ? 'TIKZ' : '???';
        print "Fig$n\t$k\t-\t$cap\n"; next;
    }
    for my $i (@inc) {
        my $f = resolve($i);
        print "Fig$n\t", kind($f), "\t", ($f // "($i)"), ($opt{$i} ? "  <<$opt{$i}>>" : ""), "\t$cap\n";
    }
}
print "# (no figure environments found)\n" unless $n;
