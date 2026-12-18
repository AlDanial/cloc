#!/usr/bin/env perl
use warnings;
use strict;
use Test::More;
use File::Copy "cp";
use File::Spec;
use File::Temp qw(tempdir);
use Cwd;
use Getopt::Std;
use JSON::PP qw(decode_json);
my %opt;
getopts('u', \%opt);  # -u to run Unix/cloc instead of ../cloc
my @Tests = (
                {
                    'name' => 'direct count git hash 1',
                    'args' => 'd9b672643d',
                    'ref'  => '../tests/outputs/git_tests/d9b672643d.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => 'direct count git hash 2',
                    'args' => 'f647093e8be3',
                    'ref'  => '../tests/outputs/git_tests/f647093e8be3.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => 'tar file f647093e8',
                    'args' => '../../tests/inputs/git_tests/contents_f647093e8.tar.gz',
                    'ref'  => '../tests/outputs/git_tests/contents_f647093e8.tar.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => 'diff f647093e8 to tar file f647093e8',
                    'args' => '--git --diff f647093e8 ../../tests/inputs/git_tests/contents_f647093e8.tar.gz',
                    'ref'  => '../tests/outputs/git_tests/diff_contents_f647093e8.tar.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => 'diff f15bf042b f647093e8b',
                    'args' => '--git --diff f15bf042b f647093e8b',
                    'ref'  => '../tests/outputs/git_tests/diff_f15bf042b_f647093e8b.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => 'diff commit with only deleted file',
                    'args' => '--strip-str-comments --git --diff 04179b6 ae0d26e',
                    'ref'  => '../tests/outputs/git_tests/04179b6_ae0d26e.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => 'diff commit with only added file',
                    'args' => '--strip-str-comments --git --diff f15bf04 d9b6726',
                    'ref'  => '../tests/outputs/git_tests/f15bf04_d9b6726.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                # cannot use HEAD~1 HEAD as the diff is not deterministic
                {
                    'name' => 'count and diff part I',
                    'args' => '--strip-str-comments  --git --count-and-diff 3b359b4904 f647093e8be',
                    'ref'  => '../tests/outputs/git_tests/count_and_diff.yaml.HEAD',
                    'cd'   => 'cloc_submodule_test',
                    'results'  => 'results.yaml.f647093e8be',
                },

                {
                    'name' => 'count and diff part II',
                    'args' => '--strip-str-comments  --git --count-and-diff 3b359b4904 f647093e8be',
                    'ref'  => '../tests/outputs/git_tests/count_and_diff.yaml.HEAD~1',
                    'cd'   => 'cloc_submodule_test',
                    'results'  => 'results.yaml.3b359b4904',
                },

                {
                    'name' => 'count and diff part III',
                    'args' => '--strip-str-comments  --git --count-and-diff 3b359b4904 f647093e8be',
                    'ref'  => '../tests/outputs/git_tests/count_and_diff.yaml.diff.HEAD~1.HEAD',
                    'cd'   => 'cloc_submodule_test',
                    'results'  => 'results.yaml.diff.3b359b4904.f647093e8be',
                },

                {
                    'name' => 'file size filter with --vcs, #599',
                    'args' => '--vcs=git --max-file-size 0.0001 .',
                    'ref'  => '../tests/outputs/issues/599/results.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => '--git-diff-{rel,all} with --exclude-list-file, #735',
                    'args' => '--exclude-list-file ../../tests/inputs/issues/735/excludes.txt --git --diff f15bf042b f647093e8b',
                    'ref'  => '../tests/outputs/issues/735/results.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

                {
                    'name' => '--vcs=git from non-git directory, #772',
                    'args' => '--vcs=git cloc_submodule_test',
                    'ref'  => '../tests/outputs/issues/772/results.yaml',
                    'cd'   => '.',
                },

                {
                    'name' => '--exclude-lang with --git --diff and all additions, #917',
                    'args' => '--git --diff ../../tests/inputs/issues/917/empty.tar f647093e8b --exclude-lang=C',
                    'ref'  => '../tests/outputs/issues/917/results.yaml',
                    'cd'   => 'cloc_submodule_test',
                },

            );

my $Verbose = 0;
my $cloc;

if (!-d 'cloc_submodule_test') {
    print "-" x 79, "\n";
    print "Directory 'cloc_submodule_test' is not found; git tests skipped.\n";
    print "To enable the tests, create the directory with\n";
    print "    git submodule add -f https://github.com/AlDanial/cloc_submodule_test.git\n";
    ok( 0, "git tests");
    print "-" x 79, "\n";
} else {
    my $results  = 'results.yaml';
    my $work_dir = getcwd;
       $cloc     = "$work_dir/../cloc";                 # all-purpose version
       $cloc     = "$work_dir/cloc" if defined $opt{u}; # Unix-tuned version

    my $Run = "$cloc --quiet --yaml --out $results ";
    foreach my $t (@Tests) {
        chdir($t->{'cd'}) if defined $t->{'cd'};
        print  $Run . $t->{'args'} if $Verbose;
        system($Run . $t->{'args'});
        my %this = ();
        if (defined $t->{'results'}) {
            ok(-e $t->{'results'}, $t->{'name'} . " created output");
            %this = load_yaml($t->{'results'});
        } else {
            ok(-e $results       , $t->{'name'} . " created output");
            %this = load_yaml($results);
        }
        unlink $results;
        chdir($work_dir) if defined $t->{'cd'};
        my %ref  = load_yaml($t->{'ref'});

        is_deeply(\%ref, \%this, $t->{'name'} . " results match");
    }

    subtest 'git diff across multiple archive batches (#1004)' => sub {
        my $repo = tempdir(TMPDIR => 1, CLEANUP => 1);
        local $ENV{GIT_CONFIG_NOSYSTEM} = 1;
        local $ENV{GIT_CONFIG_GLOBAL} = File::Spec->devnull();
        my @git = ('git', '-C', $repo, '-c', 'user.name=cloc test',
                   '-c', 'user.email=cloc-test@example.invalid');
        system(@git, 'init', '-q') == 0 or die "git init failed";

        for my $commit ('before', 'after') {
            for my $i (1..1005) {
                my $filename = File::Spec->catfile($repo, sprintf('f%04d.py', $i));
                open my $file, '>', $filename or die "Cannot write $filename: $!";
                print {$file} "x = $i\n";
                print {$file} "y = 2\n" if $commit eq 'after';
                close $file or die "Cannot close $filename: $!";
            }
            if ($commit eq 'after') {
                # Shift the batch boundary on the second side only.
                my $filename = File::Spec->catfile($repo, 'f0000.py');
                open my $file, '>', $filename or die "Cannot write $filename: $!";
                print {$file} "other = 0\n";
                close $file or die "Cannot close $filename: $!";
            }
            system(@git, 'add', '.') == 0 or die "git add failed";
            system(@git, 'commit', '-q', '-m', $commit) == 0 or die "git commit failed";
        }

        chdir $repo or die "Cannot enter $repo: $!";
        my $status = system($^X, $cloc, '--git', '--diff', '--by-file', '--json', '--quiet',
                            '--out', 'counts.json', 'HEAD~1', 'HEAD');
        chdir $work_dir or die "Cannot return to $work_dir: $!";
        is($status, 0, 'cloc succeeds') or return;

        open my $output, '<', File::Spec->catfile($repo, 'counts.json') or die "Cannot read counts: $!";
        local $/;
        my $counts = decode_json(<$output>);
        is($counts->{SUM}{added}{code}, 1006, 'counts every added line');
        is($counts->{SUM}{removed}{code}, 0, 'does not report false removals');
        is($counts->{same}{'f1000.py'}{code}, 1, 'pairs a file on different sides of the boundary');
        is($counts->{added}{'f1005.py'}{code}, 1, 'includes a file in both second batches');
    };
}
done_testing();
print "Finished testing $cloc\n";

sub load_yaml { # {{{1
    my ($file, ) = @_;
    my %result = ();
    if (!-r $file) {
        warn "File not found: $file\n";
        return %result;
    }
    open IN, $file or return %result;
    my $section = undef;
    while (<IN>) {
        next if /^\s*#/ or /^--/;
        if (/^\s*'?(.*?)'?\s*:\s*$/) {
            $section = $1;
            next;
        }
        next unless defined $section;
        next if $section eq 'header';
        chomp;
        s/\s+//g;
        my ($K, $V) = split(':');
        $result{$section}{$K} = $V;
    }
    close IN;
    return %result
} # 1}}}
