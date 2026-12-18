#!/usr/bin/perl
# 拉取 arXiv 论文的题目/作者/年份/备注，缓存到 catalog/papers_meta.tsv。
# 用法: perl tools/arxiv_meta.pl <arXiv编号> [...]      或   perl tools/arxiv_meta.pl --from-papers
use strict;
use warnings;
use File::Basename;
use Cwd 'abs_path';

my $root = abs_path(dirname($0) . "/..");
my $out  = "$root/catalog/papers_meta.tsv";
my $UA   = 'figure-study-script/0.1';

my @ids = @ARGV;
if (@ids && $ids[0] eq '--from-papers') {
    @ids = ();
    open my $p, '<', "$root/catalog/papers.txt" or die $!;
    while (<$p>) { next if /^\s*(#|$)/; my ($id) = split /\s*\|\s*/; push @ids, $id; }
    close $p;
}
my %have;
if (-e $out) { open my $o, '<', $out or die $!; while (<$o>) { my ($id) = split /\t/; $have{$id} = 1 } close $o; }
@ids = grep { !$have{$_} } @ids;
exit 0 unless @ids;

sub clean { my $s = shift // ''; $s =~ s/\s+/ /g; $s =~ s/^ | $//g; $s =~ s/&amp;/&/g; $s =~ s/&lt;/</g; $s =~ s/&gt;/>/g; $s =~ s/&quot;/"/g; $s =~ s/&apos;/'/g; $s }

open my $o, '>>', $out or die $!;
while (my @batch = splice(@ids, 0, 40)) {
    my $url = "https://export.arxiv.org/api/query?id_list=" . join(',', @batch) . "&max_results=" . scalar(@batch);
    open my $c, '-|', 'curl', '-sL', '-A', $UA, '-m', '120', $url or die $!;
    my $xml = do { local $/; <$c> } // ''; close $c;
    for my $e (split /<entry>/, $xml) {
        next unless $e =~ m{<id>http://arxiv\.org/abs/([^<]+?)(?:v\d+)?</id>};
        my $id = $1;
        my $title = clean($e =~ m{<title>(.*?)</title>}s ? $1 : '');
        my $year  = $e =~ m{<published>(\d{4})} ? $1 : '';
        my @au    = map { clean($_) } $e =~ m{<author>\s*<name>(.*?)</name>}sg;
        my $com   = clean($e =~ m{<arxiv:comment[^>]*>(.*?)</arxiv:comment>}s ? $1 : '');
        my $jref  = clean($e =~ m{<arxiv:journal_ref[^>]*>(.*?)</arxiv:journal_ref>}s ? $1 : '');
        my $doi   = clean($e =~ m{<arxiv:doi[^>]*>(.*?)</arxiv:doi>}s ? $1 : '');
        print $o join("\t", $id, $year, $title, join('; ', @au), $com, $jref, $doi), "\n";
        print STDERR "meta $id: $title\n";
    }
    sleep 3;
}
close $o;
