# latexmk configuration of the manual. latexmk reads this file in every build
# from this folder: CI, the build command in AGENTS.md and an editor that
# builds with latexmk.

# The index. A bold page is the definition of an entry (see \owix in
# main.tex). If the same entry also has a plain reference on that page,
# makeindex prints the page twice, once plain and once bold. ow_makeindex
# drops those plain references from the .idx and pipes the rest to
# makeindex, so that only the bold page is left. The .idx file itself is not
# changed. hyperref writes a plain page as |hyperpage and a bold page as
# |hyperxindexformat{\textbf}.
$makeindex = 'internal ow_makeindex %O -o %D %S';

sub ow_makeindex {
    my @opts = @_;
    my $idx = pop @opts;
    (my $ilg = $idx) =~ s/\.idx$/.ilg/;
    open(my $in, '<', $idx) or return 1;
    my @entries = <$in>;
    close $in;
    my %bold;
    foreach (@entries) {
        $bold{"$1\n$2"} = 1 if /^\\indexentry\{(.*)\|hyperx?indexformat\{\\textbf\}\}\{(.*)\}\s*$/;
    }
    my @kept = grep { !(/^\\indexentry\{(.*)\|hyperpage\}\{(.*)\}\s*$/ && $bold{"$1\n$2"}) } @entries;
    open(my $mi, '|-', 'makeindex', @opts, '-t', $ilg) or return 1;
    print $mi @kept;
    close $mi;
    return $? >> 8;
}
