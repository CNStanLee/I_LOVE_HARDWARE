#!/usr/bin/perl
# 把候选论文与许可核验结果合并，列出可以合法取图（CC 许可）的论文。
# 用法: perl tools/cc_candidates.pl [层号] [--all]      （--all 同时列出非 CC 的）
use strict;
use warnings;
use File::Basename;
use Cwd 'abs_path';

my $root = abs_path(dirname($0) . "/..");
my ($tier, $all);
for (@ARGV) { if ($_ eq '--all') { $all = 1 } else { $tier = $_ } }

my %lic;
open my $l, '<', "$root/catalog/licenses.tsv" or die $!;
while (<$l>) { chomp; my ($id, $u) = split /\t/; $lic{$id} = $u; }
close $l;

my %used;
if (open my $p, '<', "$root/catalog/papers.txt") { while (<$p>) { $used{$1} = 1 if /^\s*([\w.\/-]+)\s*\|/ } close $p; }

open my $c, '<', "$root/catalog/candidates.tsv" or die $!;
my ($n, $ncc, $nchecked) = (0, 0, 0);
while (<$c>) {
    chomp; my ($t, $id, $year, $cat, $title, $com, $jref, $how) = split /\t/, $_, -1;
    next if $t eq 'tier' || ($tier && $t ne $tier);
    $n++;
    my $u = $lic{$id}; next unless defined $u; $nchecked++;
    my $short = $u =~ m{licenses/([a-z-]+)/} ? "CC-" . uc($1) : $u =~ /zero/ ? 'CC0' : '';
    $short = '' if $u =~ /nonexclusive/;
    $ncc++ if $short;
    next unless $short || $all;
    my $v = "$com $jref"; $v =~ s/\d+ pages?,?//g; $v =~ s/\d+ (figures?|tables?),?//g; $v =~ s/\s+/ /g; $v =~ s/^ //;
    printf "%s%s | T%s | %s | %-11s | %s | %s\n", ($used{$id} ? '*' : ' '), $id, $t, $year, ($short || 'non-CC'), substr($title, 0, 78), substr($v, 0, 70);
}
close $c;
print STDERR "candidates: $n, license checked: $nchecked, CC-licensed: $ncc\n";
