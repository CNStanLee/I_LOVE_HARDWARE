#!/usr/bin/perl
# 逐篇读取 arXiv 摘要页上的许可证链接，结果缓存到 licenses.tsv。
# 用法: perl tools/arxiv_license.pl catalog/candidates.tsv catalog/licenses.tsv
#   candidates.tsv 第 2 列为 arXiv 编号；也可直接传一个每行一个编号的文本文件。
use strict;
use warnings;

my ($in, $out) = @ARGV;
die "usage: $0 candidates.tsv licenses.tsv\n" unless $in && $out;
my $UA = 'figure-study-script/0.1';

my %have;
if (-e $out) {
    open my $o, '<', $out or die $!;
    while (<$o>) { chomp; my ($id, $lic) = split /\t/; $have{$id} = $lic if defined $lic; }
    close $o;
}

my @ids;
open my $i, '<', $in or die "$in: $!";
while (<$i>) {
    chomp; s/\r$//;
    my @f = split /\t/;
    my $id = @f > 1 ? $f[1] : $f[0];
    next unless defined $id && $id =~ m{^(\d{4}\.\d{4,5}|[a-z-]+/\d{7})$};
    push @ids, $id unless exists $have{$id};
}
close $i;
print STDERR scalar(@ids), " to check\n";

open my $o, '>>', $out or die $!;
select((select($o), $| = 1)[0]);
my $k = 0;
for my $id (@ids) {
    open my $c, '-|', 'curl', '-sL', '-A', $UA, '-m', '60', "https://arxiv.org/abs/$id" or die $!;
    my $html = do { local $/; <$c> } // ''; close $c;
    my $lic = 'UNKNOWN';
    if ($html =~ m{href="https?://(creativecommons\.org/[^"]+|arxiv\.org/licenses/[^"]+)"}i) {
        $lic = $1; $lic =~ s{/$}{};
    }
    print $o "$id\t$lic\n";
    $k++;
    print STDERR "  $k/", scalar(@ids), " $id $lic\n" if $k % 25 == 0;
    sleep 2;
}
close $o;
print STDERR "done\n";
