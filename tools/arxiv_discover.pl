#!/usr/bin/perl
# 检索 arXiv，找出发表在硬件顶刊/顶会的候选论文。
# 用法: perl tools/arxiv_discover.pl catalog/queries.tsv catalog/candidates.tsv
# queries.txt 每行: 层号 | 最大条数 | arXiv 查询式
#   以 ti: 开头的查询式视为"点名"论文，不做会议/期刊过滤。
use strict;
use warnings;

my ($qf, $out) = @ARGV;
die "usage: $0 queries.tsv candidates.tsv\n" unless $qf && $out;
my $UA = 'figure-study-script/0.1';

# 顶刊顶会关键字（出现在 arXiv 的 comment / journal_ref 字段中才保留）
my $VENUE = qr/\b(?:FPGA\s*'?\s*\d{2,4}|ISFPGA|Field[- ]Programmable Gate Arrays|FCCM|Custom Computing Machines|FPL\b|Field[- ]Programmable Logic|FPT\b|Field[- ]Programmable Technology|DAC\b|Design Automation Conference|ICCAD|DATE\b|Design, Automation|ASP-?DAC|ISCA\b|Symposium on Computer Architecture|MICRO\b|Microarchitecture|HPCA|ASPLOS|ISSCC|JSSC|Solid-State Circuits|VLSI|TCAD|Computer-Aided Design|TRETS|Reconfigurable Technology|Transactions on Computers|TCAS|Circuits and Systems|ISCAS|CICC|ESSCIRC|ESSERC|ARITH|Computer Arithmetic|JETCAS|Proceedings of the IEEE|TPDS|Parallel and Distributed Systems|Supercomputing|SC\s*'?\d\d|ISLPED|Computer Architecture Letters|IEEE Micro|Hot Chips|NeurIPS|ICML|ICLR|MLSys|TECS|TODAES|ISPASS|TACO|Nature Electronics|Nature Machine Intelligence|JINST)\b/;

my (%seen, @rows);
if (-e $out) {    # 续跑：保留已有结果
    open my $o, '<', $out or die $!;
    while (<$o>) { chomp; my @f = split /\t/; next if $f[1] eq 'id'; $seen{$f[1]} = 1; push @rows, $_; }
    close $o;
}

sub enc { my $s = shift; $s =~ s/([^A-Za-z0-9_.~:-])/sprintf("%%%02X", ord($1))/ge; $s }
sub clean { my $s = shift // ''; $s =~ s/\s+/ /g; $s =~ s/^ | $//g; $s =~ s/&amp;/&/g; $s =~ s/&lt;/</g; $s =~ s/&gt;/>/g; $s =~ s/&quot;/"/g; $s =~ s/&apos;/'/g; $s }

open my $q, '<', $qf or die "$qf: $!";
while (my $line = <$q>) {
    chomp $line; $line =~ s/\r$//;
    next if $line =~ /^\s*(#|$)/;
    my ($tier, $max, $query) = split /\s*\|\s*/, $line, 3;
    my $named = $query =~ /^ti:/ ? 1 : 0;
    my $url = "https://export.arxiv.org/api/query?search_query=" . enc($query)
            . "&start=0&max_results=$max&sortBy=relevance";
    open my $c, '-|', 'curl', '-sL', '-A', $UA, '-m', '90', $url or die $!;
    local $/; my $xml = <$c> // ''; close $c;
    my ($n, $kept) = (0, 0);
    for my $e (split /<entry>/, $xml) {
        next unless $e =~ m{<id>http://arxiv\.org/abs/([^<]+?)(?:v\d+)?</id>};
        my $id = $1; $n++;
        my $title = clean($e =~ m{<title>(.*?)</title>}s ? $1 : '');
        my $year  = $e =~ m{<published>(\d{4})} ? $1 : '';
        my $com   = clean($e =~ m{<arxiv:comment[^>]*>(.*?)</arxiv:comment>}s ? $1 : '');
        my $jref  = clean($e =~ m{<arxiv:journal_ref[^>]*>(.*?)</arxiv:journal_ref>}s ? $1 : '');
        my $cat   = $e =~ m{<arxiv:primary_category[^>]*term="([^"]+)"} ? $1 : '';
        next if $seen{$id};
        next unless $named || "$com $jref" =~ $VENUE;
        $seen{$id} = 1; $kept++;
        push @rows, join("\t", $tier, $id, $year, $cat, $title, $com, $jref, $named ? 'named' : 'venue');
    }
    print STDERR sprintf("T%s %-70s got %3d kept %3d\n", $tier, substr($query, 0, 70), $n, $kept);
    sleep 3;    # arXiv API 礼貌间隔
}
close $q;

open my $o, '>', $out or die $!;
print $o join("\t", qw(tier id year cat title comment journal_ref how)), "\n";
print $o "$_\n" for @rows;
close $o;
print STDERR "total candidates: ", scalar(@rows), "\n";
