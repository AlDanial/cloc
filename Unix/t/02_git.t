#!/usr/bin/env perl
use warnings;
use strict;
use Test::More;
use File::Copy "cp";
use File::Spec;
use File::Temp qw(tempdir tempfile);
use Cwd;
use Getopt::Std;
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
my $work_dir = getcwd;
my $cloc     = "$work_dir/../cloc";                 # all-purpose version
   $cloc     = "$work_dir/cloc" if defined $opt{u}; # Unix-tuned version

if (!-d 'cloc_submodule_test') {
    print "-" x 79, "\n";
    print "Directory 'cloc_submodule_test' is not found; git tests skipped.\n";
    print "To enable the tests, create the directory with\n";
    print "    git submodule add -f https://github.com/AlDanial/cloc_submodule_test.git\n";
    ok( 0, "git tests");
    print "-" x 79, "\n";
} else {
    my $results  = 'results.yaml';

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
}

# The tests below make their own repositories, so they do not need
# cloc_submodule_test.  Keep the user's git configuration out of them.
$ENV{GIT_CONFIG_NOSYSTEM} = 1;
$ENV{GIT_CONFIG_GLOBAL}   = File::Spec->devnull();

subtest 'git diff of more than 1,000 changed files (#1004)' => sub {
    my ($repo, @git) = new_repo();
    write_files($repo, map { (sprintf('f%04d.py', $_) => "x = $_\n") } 1..1005);
    commit_all(@git);
    write_files($repo, map { (sprintf('f%04d.py', $_) => "x = $_\ny = 2\n") } 1..1005);
    # A file on the second side only, so the sides differ in size.
    write_files($repo, 'f0000.py' => "other = 0\n");
    commit_all(@git);

    my ($status, %counts) = run_cloc_diff($repo);
    is($status, 0, 'cloc succeeds') or return;
    # load_yaml() keeps the last section of each name: the SUM block.
    is($counts{added}{code}     , 1006, 'counts every added line');
    is($counts{removed}{code}   ,    0, 'reports no removed lines');
    is($counts{modified}{nFiles}, 1005, 'pairs every file on both sides');
    is($counts{added}{nFiles}   ,    1, 'counts the new file as added');
};

subtest 'a file name in a git diff is not run as a command' => sub {
    plan skip_all => 'needs POSIX file names' if $^O eq 'MSWin32';
    my ($repo, @git) = new_repo();
    write_files($repo, 'base.c' => "int a;\n");
    commit_all(@git);
    my $marker = 'cloc_ran_a_file_name';
    write_files($repo, "q'\$(touch $marker).c" => "int b;\n");
    commit_all(@git);

    run_cloc_diff($repo);
    ok(!-e File::Spec->catfile($repo, $marker), 'the command was not run');
};

subtest 'files with unusual names are counted in a git diff' => sub {
    plan skip_all => 'needs POSIX file names' if $^O eq 'MSWin32';
    my ($repo, @git) = new_repo();
    write_files($repo, 'base.c' => "int a;\n");
    commit_all(@git);
    # git quotes the last two names in its output; "caf\xc3\xa9" is
    # café in UTF-8.
    write_files($repo, "it's.c"           => "int b;\n",
                       'two words.c'      => "int c;\n",
                       'say "hi".c'       => "int d;\n",
                       "caf\xc3\xa9.c"    => "int e;\n");
    commit_all(@git);

    my ($status, %counts) = run_cloc_diff($repo);
    is($status, 0, 'cloc succeeds') or return;
    is($counts{added}{nFiles}, 4, 'counts every new file');
};

subtest 'git diff from a subdirectory counts that subdirectory' => sub {
    my ($repo, @git) = new_repo();
    mkdir File::Spec->catdir($repo, 'sub') or die "Cannot make sub: $!";
    write_files($repo, 'top.c'                           => "int t;\n",
                       File::Spec->catfile('sub', 'a.c') => "int a;\n",
                       File::Spec->catfile('sub', 'b.c') => "int b;\n");
    commit_all(@git);
    write_files($repo, 'top.c'                           => "int t;\nint u;\n",
                       File::Spec->catfile('sub', 'a.c') => "int a;\nint c;\n",
                       File::Spec->catfile('sub', 'b.c') => "int b;\nint d;\n");
    commit_all(@git);

    my ($status, %counts) = run_cloc_diff($repo, 'sub');
    is($status, 0, 'cloc succeeds') or return;
    is($counts{added}{code}     , 2, 'counts the lines added in the subdirectory');
    is($counts{modified}{nFiles}, 2, 'pairs the files in the subdirectory');
};

subtest 'files marked export-ignore stay out of a git diff' => sub {
    my ($repo, @git) = new_repo();
    write_files($repo, '.gitattributes' => "skipped.c export-ignore\n",
                       'skipped.c'      => "int a;\n",
                       'kept.c'         => "int a;\n");
    commit_all(@git);
    # .gitattributes itself is unchanged, so it is not one of the files
    # to compare, yet git archive must still honor it.
    write_files($repo, 'skipped.c' => "int a;\nint b;\n",
                       'kept.c'    => "int a;\nint b;\n");
    commit_all(@git);

    my ($status, %counts) = run_cloc_diff($repo);
    is($status, 0, 'cloc succeeds') or return;
    is($counts{added}{code}, 1, 'counts only the file not marked');
};

subtest 'a symbolic link in a commit cannot redirect files elsewhere' => sub {
    plan skip_all => 'needs symbolic links' if $^O eq 'MSWin32';
    my ($repo, @git) = new_repo();
    my $outside = tempdir(TMPDIR => 1, CLEANUP => 1);
    # A crafted commit which git itself would never make: a symbolic
    # link 'evil' to a directory outside the repository, and a file
    # whose tree entry is named 'evil/payload.py'.  The 999 files
    # before them put the two in different groups of 1,000 files,
    # which cloc 2.13 extracted with separate tar commands.
    my $blob    = git_object(\@git, 'blob', "x = 1\n");
    my $link    = git_object(\@git, 'blob', $outside);
    my $payload = git_object(\@git, 'blob', "payload = 1\n");
    my $before  = git_tree(\@git, ['100644', 'base.py', $blob]);
    my $after   = git_tree(\@git,
                           (map { ['100644', sprintf('a%04d.py', $_), $blob] } 1..999),
                           ['120000', 'evil'           , $link   ],
                           ['100644', 'evil/payload.py', $payload]);
    my $c1 = git_output(@git, 'commit-tree', '-m', 'before', $before);
    my $c2 = git_output(@git, 'commit-tree', '-m', 'after', '-p', $c1, $after);
    system(@git, 'update-ref', 'HEAD', $c2) == 0 or die "git update-ref failed";

    my ($status) = run_cloc_diff($repo);
    ok(!-e File::Spec->catfile($outside, 'payload.py'), 'nothing written through the link');
    is($status, 0, 'cloc succeeds');
};

done_testing();
print "Finished testing $cloc\n";

sub new_repo { # {{{1
    # Make an empty git repository in a temporary directory.  Return
    # its path and the git command to use in it.
    my $repo = tempdir(TMPDIR => 1, CLEANUP => 1);
    my @git  = ('git', '-C', $repo, '-c', 'user.name=cloc test',
                '-c', 'user.email=cloc-test@example.invalid');
    system(@git, '-c', 'init.defaultBranch=main', 'init', '-q') == 0
        or die "git init failed";
    return ($repo, @git);
} # 1}}}
sub write_files { # {{{1
    # write_files($dir, name1 => contents1, name2 => contents2, ...)
    my ($dir, %contents) = @_;
    foreach my $name (keys %contents) {
        my $path = File::Spec->catfile($dir, $name);
        open my $fh, '>', $path or die "Cannot write $path: $!";
        print {$fh} $contents{$name};
        close $fh or die "Cannot close $path: $!";
    }
} # 1}}}
sub commit_all { # {{{1
    my (@git) = @_;
    system(@git, 'add', '-A') == 0 or die "git add failed";
    system(@git, 'commit', '-q', '-m', 'commit') == 0 or die "git commit failed";
} # 1}}}
sub git_output { # {{{1
    # Run a command without a shell and return its output, chomped.
    my (@cmd) = @_;
    open my $fh, '-|', @cmd or die "Cannot run $cmd[0]: $!";
    my $output = do { local $/; <$fh> };
    close $fh or die "Failed: @cmd";
    chomp $output;
    return $output;
} # 1}}}
sub git_object { # {{{1
    # Write a raw git object, unchecked, and return its id.
    my ($ra_git, $type, $contents) = @_;
    my ($fh, $file) = tempfile(TMPDIR => 1, UNLINK => 1);
    binmode $fh;
    print {$fh} $contents;
    close $fh or die "Cannot close $file: $!";
    return git_output(@{$ra_git}, 'hash-object', '-w', '--literally',
                      '-t', $type, $file);
} # 1}}}
sub git_tree { # {{{1
    # Write a tree object from [mode, name, id] entries, which must
    # already be in git's order.
    my ($ra_git, @entries) = @_;
    my $tree = join '', map { "$_->[0] $_->[1]\0" . pack('H*', $_->[2]) } @entries;
    return git_object($ra_git, 'tree', $tree);
} # 1}}}
sub run_cloc_diff { # {{{1
    # Run 'cloc --git --diff HEAD~1 HEAD' in $repo, or in its
    # subdirectory $subdir.  Return its exit status and its YAML output
    # as parsed by load_yaml().
    my ($repo, $subdir) = @_;
    my $dir = defined $subdir ? File::Spec->catdir($repo, $subdir) : $repo;
    my $out = File::Spec->catfile(tempdir(TMPDIR => 1, CLEANUP => 1), 'results.yaml');
    chdir $dir or die "Cannot enter $dir: $!";
    my $status = system($^X, $cloc, '--git', '--diff', '--yaml', '--quiet',
                        '--out', $out, 'HEAD~1', 'HEAD');
    chdir $work_dir or die "Cannot return to $work_dir: $!";
    return ($status, -r $out ? load_yaml($out) : ());
} # 1}}}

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
