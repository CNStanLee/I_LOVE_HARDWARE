#!/usr/bin/perl
# 读取论文原图（PDF）自带的元数据：是用什么软件导出的、页面尺寸、内嵌了哪些字体、有没有内嵌位图、图里有哪些文字。
# “结果图是用什么工具画的、用什么字体”这类统计就来自这里，是 PDF 文件自己记录的信息，不是猜的。
#
# 用法: perl tools/fig_meta.pl            处理 .cache/inventory.tsv 里的全部矢量图文件 -> .cache/figmeta.tsv
#       perl tools/fig_meta.pl --catalog  只处理已收进图库的图（catalog/figures.txt）   -> catalog/figures_meta.tsv
#                                         没有源码缓存的图保留 figures_meta.tsv 里原有的记录
# 列: arxiv  file  slug  pages  width_pt  height_pt  creator  producer  tool  fonts  type3  images  text
#   tool   由 creator / producer 归并出的绘图工具（见下面的 tool_of）
#   fonts  内嵌字体的名字（去掉子集前缀），分号分隔
#   type3  内嵌的 Type 3 字体个数（Matplotlib 默认导出的就是 Type 3，IEEE 的 PDF 检查不接受）
#   images 内嵌位图的个数
use strict;
use warnings;
use utf8;
use File::Basename;
use Cwd 'abs_path';

binmode(STDOUT, ':encoding(UTF-8)'); binmode(STDERR, ':encoding(UTF-8)');
my $root    = abs_path(dirname($0) . "/..");
my $catalog = grep { $_ eq '--catalog' } @ARGV;

sub tool_of {    # creator / producer -> 绘图工具
    my $s = join ' | ', map { $_ // '' } @_;
    return 'Matplotlib'            if $s =~ /matplotlib/i;
    return 'Excel'                 if $s =~ /Excel/i;
    return 'PowerPoint'            if $s =~ /PowerPoint/i;
    return 'Visio'                 if $s =~ /Visio/i;
    return 'Word'                  if $s =~ /Microsoft.*Word/i;
    return 'draw.io'               if $s =~ /draw\.?io|diagrams\.net/i;
    return 'draw.io'               if $s =~ /HeadlessChrome/ && $s =~ /pdf-lib/;    # draw.io 网页版的导出服务
    return 'Inkscape'              if $s =~ /inkscape/i;
    return 'Illustrator'           if $s =~ /Illustrator/i;
    return 'CorelDRAW'             if $s =~ /Corel/i;
    return 'R'                     if $s =~ /\bR Graphics|^R \d|ggplot/i;
    return 'MATLAB'                if $s =~ /MATLAB|MathWorks/i;
    return 'gnuplot'               if $s =~ /gnuplot/i;
    return 'Origin'                if $s =~ /Origin(Lab|Pro)?\b/i;
    return 'Plotly'                if $s =~ /plotly|kaleido/i;
    return 'OmniGraffle'           if $s =~ /OmniGraffle/i;
    return 'Keynote'               if $s =~ /Keynote/i;
    return 'Canva'                 if $s =~ /Canva/i;
    return 'Affinity'              if $s =~ /Affinity/i;
    return 'Figma'                 if $s =~ /Figma/i;
    return 'LibreOffice'           if $s =~ /LibreOffice|OpenOffice/i;
    return 'Google 文档 / 幻灯片'  if $s =~ /^Google\b|Google (Docs|Slides|Sheets|Drawings)/i;
    return 'LaTeX（TikZ / pgfplots）' if $s =~ /\bTeX\b|pdfTeX|LuaTeX|XeTeX|dvips|dvipdfm|pgf/i;
    return 'Chromium 导出（draw.io 桌面版等）' if $s =~ /Skia\/PDF|Chromium|Chrome/i;
    return 'macOS 导出（Quartz）'  if $s =~ /Quartz PDFContext|Mac OS X|macOS/i;
    return 'cairo'                 if $s =~ /cairo/i;
    return 'Windows 打印（Distiller 等）' if $s =~ /Distiller|PScript|Print To PDF/i;
    return 'Ghostscript'           if $s =~ /Ghostscript|ps2pdf|epstopdf/i;
    return '其他'                  if $s =~ /[^| ]/;
    return '未记录';
}
sub run { my @c = @_; open my $p, '-|', @c or return ''; local $/; my $o = <$p> // ''; close $p; utf8::decode($o); $o }
sub clean { my $s = shift // ''; $s =~ s/[\t\r\n]+/ /g; $s =~ s/\s+/ /g; $s =~ s/^ | $//g; $s }

sub meta {
    my ($path) = @_;
    my %m = (pages => '', w => '', h => '', creator => '', producer => '', fonts => '', type3 => 0, images => 0, text => '');
    if ($path =~ /\.pdf$/i) {
        my $info = run('pdfinfo', $path);
        $m{creator}  = clean($1) if $info =~ /^Creator:\s*(.*)$/m;
        $m{producer} = clean($1) if $info =~ /^Producer:\s*(.*)$/m;
        $m{pages}    = $1        if $info =~ /^Pages:\s*(\d+)/m;
        @m{qw(w h)}  = ($1, $2)  if $info =~ /^Page size:\s*([\d.]+) x ([\d.]+)/m;
        my (%f, $t3);
        for (split /\n/, run('pdffonts', $path)) {
            next if /^name\s+type|^-{5}/;
            next unless /^(.*?)\s+(Type 1C?|Type 3|TrueType|CID Type 0C?|CID TrueType|Type 1C \(OT\)|TrueType \(OT\)|CID Type 0C \(OT\)|CID TrueType \(OT\))\s/;
            my ($name, $type) = ($1, $2);
            $t3++ if $type eq 'Type 3';
            $name =~ s/^[A-Z]{6}\+//; $name =~ s/\s+$//;
            $name = '(Type 3)' if $name eq '' || $name eq '[none]';
            $f{$name} = 1;
        }
        $m{fonts} = join(';', sort keys %f); $m{type3} = $t3 // 0;
        $m{images} = () = run('pdfimages', '-list', $path) =~ /^\s*\d+\s+\d+\s+(?:image|smask|mask|stencil)/mg;
        $m{text} = substr(clean(run('pdftotext', '-l', '1', $path, '-')), 0, 700);
    } elsif ($path =~ /\.e?ps$/i) {
        if (open my $h, '<:raw', $path) {
            my $head = ''; read($h, $head, 4000); close $h;
            $m{creator} = clean($1) if $head =~ /^%%Creator:\s*(.*)$/m;
            if ($head =~ /^%%BoundingBox:\s*(-?[\d.]+)\s+(-?[\d.]+)\s+(-?[\d.]+)\s+(-?[\d.]+)/m) { @m{qw(w h)} = ($3 - $1, $4 - $2); $m{pages} = 1; }
        }
    }
    return %m;
}

my @cols = qw(arxiv file slug pages width_pt height_pt creator producer tool fonts type3 images text);
pop @cols if $catalog;    # 入库的那份不存图里的文字，只有 .cache 里的那份存（挑图时用来看坐标轴和图例写了什么）
my (@todo, %old, $out);
if ($catalog) {
    $out = "$root/catalog/figures_meta.tsv";
    if (open my $h, '<:encoding(UTF-8)', $out) { <$h>; while (<$h>) { chomp; my @f = split /\t/, $_, -1; $old{ $f[2] } = $_; } close $h; }
    open my $h, '<:encoding(UTF-8)', "$root/catalog/figures.txt" or die $!;
    while (<$h>) {
        chomp; s/\r$//; next if /^\s*(#|$)/;
        my @f = map { s/^\s+|\s+$//gr } split /\|/;
        (my $file = $f[3]) =~ s/#.*//;
        push @todo, [ $f[2], $file, $f[1] ];
    }
    close $h;
} else {
    $out = "$root/.cache/figmeta.tsv";
    open my $h, '<:encoding(UTF-8)', "$root/.cache/inventory.tsv" or die "先运行 perl tools/inventory_figs.pl\n";
    my %seen; chomp(my $head = <$h>); my %c; my $i = 0; $c{$_} = $i++ for split /\t/, $head;
    while (<$h>) {
        chomp; my @f = split /\t/, $_, -1;
        next unless $f[ $c{kind} ] eq 'VEC'; next if $seen{"$f[0]|$f[ $c{file} ]"}++;
        push @todo, [ $f[0], $f[ $c{file} ], $f[ $c{used} ] ];
    }
    close $h;
}

open my $o, '>:encoding(UTF-8)', $out or die "$out: $!";
print $o join("\t", @cols), "\n";
my ($n, $kept, $miss) = (0, 0, 0);
for my $t (@todo) {
    my ($id, $file, $slug) = @$t;
    if ($file =~ /^\@/) {    # 从论文 PDF 页面上裁的图：是用 pgfplots / TikZ 画在源码里的，没有自己的文件元数据
        print $o join("\t", $id, $file, $slug, 1, '', '', 'TeX', '', 'LaTeX（TikZ / pgfplots）', '', 0, 0, ($catalog ? () : (''))), "\n"; $n++; next;
    }
    my $path = "$root/.cache/arxiv/$id/src/$file";
    unless (-f $path) {
        if ($catalog && $old{$slug}) { print $o "$old{$slug}\n"; $kept++ } else { $miss++ }
        next;
    }
    my %m = meta($path);
    print $o join("\t", $id, $file, $slug, @m{qw(pages w h creator producer)}, tool_of($m{creator}, $m{producer}), @m{qw(fonts type3 images)}, ($catalog ? () : ($m{text}))), "\n";
    $n++;
}
close $o;
print STDERR "读取 $n 个文件", ($kept ? "，沿用旧记录 $kept 条" : ''), ($miss ? "，缺源文件 $miss 个" : ''), " -> $out\n";
