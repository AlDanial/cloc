#!/usr/bin/env perl
use warnings;
use strict;
use Test::More;
use File::Copy "cp";
use File::Spec;
use File::Temp qw(tempdir);
use Cwd;
use Getopt::Std;
my %opt;
getopts('u', \%opt);  # -u to run Unix/cloc instead of ../cloc
my @Tests = (

               {
                   'name' => '--exclude-dir 1 (baseline for github issue #82)',
                   'args' => '--exclude-dir cc ../tests/inputs/dd',
                   'ref'  => '../tests/outputs/exclude_dir_1.yaml',
               },
               {
                   'name' => '--exclude-dir 2 (github issue #82)',
                   'cd'   => '../tests/inputs/dd',
                   'args' => '--exclude-dir cc *',
                   'ref'  => '../tests/outputs/exclude_dir_1.yaml',
               },
               {
                   'name' => '--not-match-d',
                   'cd'   => '../tests/inputs/dd',
                   'args' => '--not-match-d cc *',
                   'ref'  => '../tests/outputs/exclude_dir_1.yaml',
               },
               {
                   'name' => '--not-match-d (github issue #114 T1)',
                   'cd'   => '../tests/inputs',
                   'args' => '--by-file issues/114',
                   'ref'  => '../tests/outputs/issues/114/T1.yaml',
               },
               {
                   'name' => '--not-match-d (github issue #114 T2)',
                   'cd'   => '../tests/inputs',
                   'args' => '--by-file --not-match-d bar issues/114',
                   'ref'  => '../tests/outputs/issues/114/T2.yaml',
               },
               {
                   'name' => '--not-match-d (github issue #114 T3)',
                   'cd'   => '../tests/inputs',
                   'args' => '--by-file --not-match-d bee issues/114',
                   'ref'  => '../tests/outputs/issues/114/T3.yaml',
               },
               {
                   'name' => '--not-match-d (github issue #114 T4)',
                   'cd'   => '../tests/inputs',
                   'args' => '--by-file --not-match-d bar/bee issues/114',
                   'ref'  => '../tests/outputs/issues/114/T4.yaml',
               },
               {
                   'name' => '--not-match-d (github issue #114 T5)',
                   'cd'   => '../tests/inputs',
                   'args' => '--by-file --fullpath --not-match-d   bar issues/114',
                   'ref'  => '../tests/outputs/issues/114/T5.yaml',
               },
               {
                   'name' => '--not-match-d (github issue #114 T6)',
                   'cd'   => '../tests/inputs',
                   'args' => '--by-file --fullpath --not-match-d ./bar issues/114',
                   'ref'  => '../tests/outputs/issues/114/T6.yaml',
               },
               {
                   'name' => '--not-match-d (github issue #114 T7)',
                   'cd'   => '../tests/inputs',
                   'args' => '--by-file --fullpath --not-match-d bar/bee issues/114',
                   'ref'  => '../tests/outputs/issues/114/T7.yaml',
               },
             # {
             #     'name' => 'git submodule handling (github issue #131 T1)',
             #     'cd'   => '../tests/inputs',
             #     'args' => 'issues/131',
             #     'ref'  => '../tests/outputs/issues/131/T1.yaml',
             # },
             # {
             #     'name' => 'git submodule handling (github issue #131 T2)',
             #     'cd'   => '../tests/inputs',
             #     'args' => '--vcs git issues/131',
             #     'ref'  => '../tests/outputs/issues/131/T2.yaml',
             # },
               {
                   'name' => 'all files (github issue #132 T1)',
                   'cd'   => '../tests/inputs',
                   'args' => 'issues/132',
                   'ref'  => '../tests/outputs/issues/132/T1.yaml',
               },
               {
                   'name' => '--vcs git issues/132 (github issue #132 T2)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git issues/132',
                   'ref'  => '../tests/outputs/issues/132/T2.yaml',
               },
               {
                   'name' => '--vcs-git --exclude-dir ignore_dir (github issue #132 T3)',
                   'cd'   => '../tests/inputs/issues/132',
                   'args' => '--vcs git --exclude-dir ignore_dir .',
                   'ref'  => '../tests/outputs/issues/132/T3.yaml',
               },
               {
                   'name' => '--vcs git --fullpath --not-match-d issues/132/ignore_dir (github issue #132 T4)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git --fullpath --not-match-d issues/132/ignore_dir issues/132',
                   'ref'  => '../tests/outputs/issues/132/T4.yaml',
               },
               {
                   'name' => '--vcs git --match-f C-Ansi (github issue #132 T5)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git --match-f C-Ansi issues/132',
                   'ref'  => '../tests/outputs/issues/132/T5.yaml',
               },
               {
                   'name' => '--vcs git --match-f "\.c$" (github issue #132 T6)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git --match-f "\.c$" issues/132',
                   'ref'  => '../tests/outputs/issues/132/T6.yaml',
               },
               {
                   'name' => '--vcs "find X" (github issue #147)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs "find foo_bar"',
                   'ref'  => '../tests/outputs/issues/147/T1.yaml',
               },
               {
                   'name' => '--read-lang-def w/remove_between_general (github issue #166)',
                   'cd'   => '../tests/inputs/issues/166',
                   'args' => '--read-lang-def X fake.thy',
                   'ref'  => '../tests/outputs/issues/166/fake.thy.yaml',
               },
               {
                   'name' => '--read-lang-def w/triple_extension',
                   'cd'   => '../tests/inputs',
                   'args' => '--read-lang-def triple_lang_def.txt custom.triple.extension.js',
                   'ref'  => '../tests/outputs/custom.triple.extension.js.yaml',
               },
               {
                   'name' => 'Forth balanced parentheses #1 (github issue #183)',
                   'cd'   => '../tests/inputs/issues/183',
                   'args' => 'file.fth',
                   'ref'  => '../tests/outputs/issues/183/file.fth.yaml',
               },
               {
                   'name' => 'Forth balanced parentheses #2 (github issue #183)',
                   'cd'   => '../tests/inputs/issues/183',
                   'args' => 'eval1957.SACunidir.fr',
                   'ref'  => '../tests/outputs/issues/183/eval1957.SACunidir.fr.yaml',
               },
               {
                   'name' => 'diff identical files (github issue #280)',
                   'cd'   => '../tests/inputs/issues/280',
                   'args' => '--diff L R',
                   'ref'  => '../tests/outputs/issues/280/280.yaml',
               },
               {
                   'name' => 'diff identical files by file (github issue #280)',
                   'cd'   => '../tests/inputs/issues/280',
                   'args' => '--by-file --diff L R',
                   'ref'  => '../tests/outputs/issues/280/280_by_file.yaml',
               },

               {
                   'name' => '--follow-links, --not-match-d, --fullpath  1/6 (github issue #286)',
                   'cd'   => '../tests/inputs/issues/286',
                   'args' => '               --not-match-d ignore_subdir                    project',
                   'ref'  => '../tests/outputs/issues/286/1.yaml',
               },

               {
                   'name' => '--follow-links, --not-match-d, --fullpath  2/6 (github issue #286)',
                   'cd'   => '../tests/inputs/issues/286',
                   'args' => '--follow-links --not-match-d ignore_subdir                    project',

                   'ref'  => '../tests/outputs/issues/286/2.yaml',
               },

               {
                   'name' => '--follow-links, --not-match-d, --fullpath  3/6 (github issue #286)',
                   'cd'   => '../tests/inputs/issues/286',
                   'args' => '               --not-match-d ignore_subdir --fullpath         project',

                   'ref'  => '../tests/outputs/issues/286/3.yaml',
               },

               {
                   'name' => '--follow-links, --not-match-d, --fullpath  4/6 (github issue #286)',
                   'cd'   => '../tests/inputs/issues/286',
                   'args' => '--follow-links --not-match-d ignore_subdir --fullpath         project',
                   'ref'  => '../tests/outputs/issues/286/4.yaml',
               },

               {
                   'name' => '--follow-links, --not-match-d, --fullpath  5/6 (github issue #286)',
                   'cd'   => '../tests/inputs/issues/286',
                   'args' => '               --not-match-d project/ignore_subdir --fullpath project',
                   'ref'  => '../tests/outputs/issues/286/5.yaml',
               },

               {
                   'name' => '--follow-links, --not-match-d, --fullpath  6/6 (github issue #286)',
                   'cd'   => '../tests/inputs/issues/286',
                   'args' => '--follow-links --not-match-d project/ignore_subdir --fullpath project',
                   'ref'  => '../tests/outputs/issues/286/6.yaml',
               },

               {
                   'name' => '--include-ext m,lua (github issue #296)',
                   'cd'   => '../tests/inputs/issues/296',
                   'args' => '--include-ext m,lua .',
                   'ref'  => '../tests/outputs/issues/296/results.yaml',
               },

               {
                   'name' => '--strip-str-comments (github issue #245)',
                   'cd'   => '../tests/inputs/issues/245',
                   'args' => '--strip-str-comments .',
                   'ref'  => '../tests/outputs/issues/245/CRS.scala.yaml',
               },

               {
                   'name' => 'YAML --by-file output with unusual filename (github issue #312)',
                   'cd'   => '../tests/inputs/issues/312',
                   'args' => '--by-file .',
                   'ref'  => '../tests/outputs/issues/312/results.yaml',
               },

               {
                   'name' => 'custom Smarty definition (github issue #327)',
                   'cd'   => '../tests/inputs/issues/327',
                   'args' => '--force-lang-def=lang.config example.smarty2',
                   'ref'  => '../tests/outputs/issues/327/results.yaml',
               },

               {
                   'name' => 'UTF-8 output file encoding',
                   'cd'   => '../tests/inputs/issues/318',
                   'args' => '--by-file --file-encoding utf8 R*.cs',
                   'ref'  => '../tests/inputs/issues/318/Rcs.yaml',  # results in input dir
               },

               {
                   'name' => 'distinguish TeX from VB (github issue #341)',
                   'cd'   => '../tests/inputs/issues/341',
                   'args' => '.',
                   'ref'  => '../tests/outputs/issues/341/results.yaml',
               },

               {
                   'name' => '--strip-str-comments (github issue #350)',
                   'cd'   => '../tests/inputs/issues/350',
                   'args' => '--strip-str-comments .',
                   'ref'  => '../tests/outputs/issues/350/fs.go.yaml',
               },

               {
                   'name' => 'Java comments in strings, issue #365',
                   'cd'   => '../tests/inputs/issues/365',
                   'args' => 'RSpecTests.java',
                   'ref'  => '../tests/outputs/issues/365/results.yaml',
               },

               {
                   'name' => 'Arduino IDE 0xA0 characters',
                   'cd'   => '../tests/inputs/issues/370',
                   'args' => 'arduino_issue_370.ino',
                   'ref'  => '../tests/outputs/issues/370/results.yaml',
               },

               {
                   'name' => 'Python docstrings --docstring-as-code',
                   'cd'   => '../tests/inputs/issues/375',
                   'args' => '--docstring-as-code docstring.py',
                   'ref'  => '../tests/outputs/issues/375/results.yaml',
               },

               {
                   'name' => 'Perl v. Prolog',
                   'cd'   => '../tests/inputs/issues/380',
                   'args' => 'wrapper.pl',
                   'ref'  => '../tests/outputs/issues/380/wrapper.pl.yaml',
               },

               {
                   'name' => 'Java comments and continuation lines issue 381',
                   'cd'   => '../tests/inputs/issues/381',
                   'args' => 'issue381.java',
                   'ref'  => '../tests/outputs/issues/381/issue381.java.yaml',
               },

               {
                   'name' => 'C comments w/ backslashed quote in strings issue 381',
                   'cd'   => '../tests/inputs/issues/381',
                   'args' => '--strip-str-comments issue381.c',
                   'ref'  => '../tests/outputs/issues/381/issue381.c.yaml',
               },

               {
                   'name' => '--exclude-content issue 396',
                   'cd'   => '../tests/inputs',
                   'args' => '--exclude-content Lambda acpclust.R sample.R utilities.R',
                   'ref'  => '../tests/outputs/issues/396/excl.yaml',
               },

               {
                   'name' => '--exclude-content w/--diff issue 396',
                   'cd'   => '../tests/inputs/issues/280',
                   'args' => '--exclude-content Copyright --diff L R',
                   'ref'  => '../tests/outputs/issues/396/excl_diff.yaml',
               },

               {
                   'name' => 'Python with /* in strings issue 405',
                   'cd'   => '../tests/inputs/issues/405',
                   'args' => 'globs.py',
                   'ref'  => '../tests/outputs/issues/405/globs.py.yaml',
               },

               {
                   'name' => '--exclude-dir and --follow-link, #407 1/3',
                   'cd'   => '../tests/inputs/issues/407',
                   'args' => '--follow-link --exclude-dir Test count_dir',
                   'ref'  => '../tests/outputs/issues/407/results1.yaml',
               },

               {
                   'name' => '--exclude-dir and --follow-link, #407 2/3',
                   'cd'   => '../tests/inputs/issues/407',
                   'args' => '--exclude-dir Test level2',
                   'ref'  => '../tests/outputs/issues/407/results2.yaml',
               },

               {
                   'name' => '--exclude-dir and --follow-link, #407 3/3',
                   'cd'   => '../tests/inputs/issues/407',
                   'args' => '--follow-link --exclude-dir Test level2',
                   'ref'  => '../tests/outputs/issues/407/results3.yaml',
               },

               {
                   'name' => 'doubly counted she-bang line, #408',
                   'cd'   => '../tests/inputs/issues/408',
                   'args' => 'badly_named_ruby.pl',
                   'ref'  => '../tests/outputs/issues/408/badly_named_ruby.yaml',
               },

               {
                   'name' => 'case insensitive file ext, #420',
                   'cd'   => '../tests/inputs/issues/420',
                   'args' => '--ignore-case-ext .',
                   'ref'  => '../tests/outputs/issues/420/results.yaml',
               },

               {
                   'name' => 'diff with --exclude-list-file, #433',
                   'cd'   => '../tests/inputs/issues/433',
                   'args' => '--exclude-list-file excl.txt --by-file --follow-links --diff L R
                   ',
                   'ref'  => '../tests/outputs/issues/433/results.yaml',
               },
               {
                   'name' => 'JavaScript comment in string, #454',
                   'cd'   => '../tests/inputs/issues/454',
                   'args' => '--strip-str-comments createServer.js',
                   'ref'  => '../tests/outputs/issues/454/createServer.js.yaml',
               },
               {
                   'name' => 'XML with no extension, #456',
                   'cd'   => '../tests/inputs/issues/456',
                   'args' => 'XML_no_ext',
                   'ref'  => '../tests/outputs/issues/456/XML_no_ext.yaml',
               },
               {
                   'name' => 'XML with unusual extension, #456',
                   'cd'   => '../tests/inputs/issues/456',
                   'args' => 'XML_weird_ext.profile',
                   'ref'  => '../tests/outputs/issues/456/XML_weird_ext.profile.yaml',
               },
               {
                   'name' => 'ignore Algorithm::Diff::sdiff() failures, #463',
                   'cd'   => '../tests/inputs/issues/463',
                   'args' => '--diff left.C right.C',
                   'ref'  => '../tests/outputs/issues/463/diff.yaml',
               },
               {
                   'name' => 'diff list input format 1, #455',
                   'cd'   => '../',
                   'args' => '--diff-list-file tests/inputs/issues/455/list.txt',
                   'ref'  => '../tests/outputs/issues/455/list.yaml',
               },
               {
                   'name' => 'diff list input format 2, #455',
                   'cd'   => '../',
                   'args' => '--diff-list-file tests/inputs/issues/455/list_align.txt',
                   'ref'  => '../tests/outputs/issues/455/list_align.yaml',
               },
               {
                   'name' => 'replace_regex with null, #472',
                   'cd'   => '../tests/inputs/issues/472',
                   'args' => '--force-lang-def lua_def.txt not_really.lua',
                   'ref'  => '../tests/outputs/issues/472/not_really.lua.yaml',
               },
               {
                   'name' => '--exclude-lang --diff 1/4, #476',
                   'cd'   => '../tests/inputs/issues/476',
                   'args' => '--diff A B',
                   'ref'  => '../tests/outputs/issues/476/all.yaml',
               },
               {
                   'name' => '--exclude-lang --diff 2/4, #476',
                   'cd'   => '../tests/inputs/issues/476',
                   'args' => "--exclude-lang 'Fortran 90' --diff A B",
                   'ref'  => '../tests/outputs/issues/476/no_fortran.yaml',
               },
               {
                   'name' => '--exclude-lang --diff 3/4, #476',
                   'cd'   => '../tests/inputs/issues/476',
                   'args' => "--exclude-lang C++ --diff A B",
                   'ref'  => '../tests/outputs/issues/476/no_cpp.yaml',
               },
               {
                   'name' => '--exclude-lang --diff 4/4, #989 (case insensitive)',
                   'cd'   => '../tests/inputs/issues/476',
                   'args' => "--exclude-lang 'fortran 90' --diff A B",
                   'ref'  => '../tests/outputs/issues/476/no_fortran.yaml',
               },
               # Next test, 482, requires an empty directory B.  Git
               # does not like this so create it at runtime.
               {
                   'name' => '--include-lang --diff, #482',
                   'cd'   => '../tests/inputs/issues/482',
                   'args' => '--include-lang C --diff A B',
                   'ref'  => '../tests/outputs/issues/482/results.yaml',
               },

               {
                   'name' => '--unicode #494',
                   'cd'   => '../tests/inputs/issues/494',
                   'args' => '--unicode --by-file P*.sql',
                   'ref'  => '../tests/outputs/issues/494/results.yaml',
               },

               {
                   'name' => '--diff-list-file #513',
                   'cd'   => '../tests/inputs/issues/513',
                   'args' => '--diff-list-file diff_list.txt',
                   'ref'  => '../tests/outputs/issues/513/results.yaml',
               },

               {
                   'name' => '--list-file BOM #502',
                   'cd'   => '../tests/inputs/issues/502',
                   'args' => '--list-file FileCounter20200715140433.txt',
                   'ref'  => '../tests/outputs/issues/502/results.yaml',
               },

               {
                   'name' => 'Julia with docstring as comment #520 1/2',
                   'cd'   => '../tests/inputs/issues/520',
                   'args' => 'julia_docstr.jl',
                   'ref'  => '../tests/outputs/issues/520/doc_as_comment.yaml',
               },

               {
                   'name' => 'Julia with docstring as comment #520 2/2',
                   'cd'   => '../tests/inputs/issues/520',
                   'args' => '--docstring-as-code julia_docstr.jl',
                   'ref'  => '../tests/outputs/issues/520/doc_as_code.yaml',
               },

               {
                   'name' => 'diff alignment on Windows #521 1/2',
                   'cd'   => '../tests/inputs/issues/521',
                   'args' => '--diff "Test 188" ../521/Test188New',
                   'ref'  => '../tests/outputs/issues/521/uniq.yaml',
               },

               {
                   'name' => 'diff alignment on Windows #521 2/2',
                   'cd'   => '../tests/inputs/issues/521',
                   'args' => '--skip-uniqueness --diff "Test 188" ../521/Test188New',
                   'ref'  => '../tests/outputs/issues/521/skip_uniq.yaml',
               },

               {
                   'name' => '--summary-cutoff (f:1) #528 1/3',
                   'cd'   => '../tests/inputs/issues/528',
                   'args' => '--summary-cutoff f:1 .',
                   'ref'  => '../tests/outputs/issues/528/cutoff_files_1.yaml',
               },

               {
                   'name' => '--summary-cutoff (c:10) #528 2/3',
                   'cd'   => '../tests/inputs/issues/528',
                   'args' => '--summary-cutoff c:10 .',
                   'ref'  => '../tests/outputs/issues/528/cutoff_code_10.yaml',
               },

               {
                   'name' => '--summary-cutoff (c:50%) #528 3/3',
                   'cd'   => '../tests/inputs/issues/528',
                   'args' => '--summary-cutoff c:50% .',
                   'ref'  => '../tests/outputs/issues/528/cutoff_code_50pct.yaml',
               },

               {
                   'name' => '--skip-leading 2 #530 1/4',
                   'cd'   => '../tests/inputs/issues/530',
                   'args' => '--skip-leading 2 .',
                   'ref'  => '../tests/outputs/issues/530/case_1.yaml',
               },

               {
                   'name' => '--skip-leading 100 #530 2/4',
                   'cd'   => '../tests/inputs/issues/530',
                   'args' => '--skip-leading 100 .',
                   'ref'  => '../tests/outputs/issues/530/case_2.yaml',
               },

               {
                   'name' => '--skip-leading 2,c,h #530 3/4',
                   'cd'   => '../tests/inputs/issues/530',
                   'args' => '--skip-leading 2,c,h .',
                   'ref'  => '../tests/outputs/issues/530/case_3.yaml',
               },

               {
                   'name' => '--skip-leading 2,C,H #530 4/4',
                   'cd'   => '../tests/inputs/issues/530',
                   'args' => '--skip-leading 2,C,H .',
                   'ref'  => '../tests/outputs/issues/530/case_4.yaml',
               },

               {
                   'name' => '--force-lang-def #537 1/2',
                   'cd'   => '../tests/inputs/issues/537',
                   'args' => '--force-lang-def my_define.txt sourceCounter.vsql',
                   'ref'  => '../tests/outputs/issues/537/results_force.yaml',
               },

               {
                   'name' => '--read-lang-def #537 2/2',
                   'cd'   => '../tests/inputs/issues/537',
                   'args' => '--read-lang-def my_define.txt sourceCounter.vsql',
                   'ref'  => '../tests/outputs/issues/537/results_read.yaml',
               },

               {
                   'name' => 'Elm empty comment, #538',
                   'cd'   => '../tests/inputs/issues/538',
                   'args' => 'add.elm',
                   'ref'  => '../tests/outputs/issues/538/add.elm.yaml',
               },

               {
                   'name' => 'Elm nested block comments, #539',
                   'cd'   => '../tests/inputs/issues/539',
                   'args' => 'nested_comments.elm',
                   'ref'  => '../tests/outputs/issues/539/nested_comments.elm.yaml',
               },

               {
                   'name' => 'preserve upper/lowercase filenames on Windows, #540',
                   'cd'   => '../tests/inputs/issues/540',
                   'args' => '--windows --by-file Hello.f',
                   'ref'  => '../tests/outputs/issues/540/Hello.f.yaml',
               },

               {
                   'name' => 'accept all file extensions in user-provided language definitions, #542',
                   'cd'   => '../tests/inputs/issues/542',
                   'args' => '--read-lang-def txt_lang_def.txtt txt_lang_def.txtt',
                   'ref'  => '../tests/outputs/issues/542/results.yaml',
               },

               {
                   'name' => 'small unicode files, #580',
                   'cd'   => '../tests/inputs/issues/580',
                   'args' => '--unicode encodingtest.cs',
                   'ref'  => '../tests/outputs/issues/580/encodingtest.cs.yaml',
               },

               {
                   'name' => 'identify autogenerated C#, #579',
                   'cd'   => '../tests/inputs/issues/579',
                   'args' => 'csharp-autogen.cs',
                   'ref'  => '../tests/outputs/issues/579/csharp-autogen.cs.yaml',
               },

               {
                   'name' => 'config file from list file directory, #577',
                   'cd'   => '../tests/inputs/issues/577',
                   'args' => '--diff-list-file diff_list_file.txt',
                   'ref'  => '../tests/outputs/issues/577/diff_list.yaml',
               },

               {
                   'name' => '--force-lang-def without XML definition, #596',
                   'cd'   => '../tests/inputs/issues/596',
                   'args' => '--force-lang-def def.txt .',
                   'ref'  => '../tests/outputs/issues/596/results.yaml',
               },

               {
                   'name' => '--csv-delimiter="#", #597',
                   'cd'   => '../tests/inputs/issues/597',
                   'args' => '--csv-delimiter="#" --exclude-lang=CSV hello.C',
                   'ref'  => '../tests/outputs/issues/597/results.yaml',
               },

               {
                   'name' => '--unicode (uninitialized value), #606',
                   'cd'   => '../tests/inputs/issues/606',
                   'args' => '--unicode in',
                   'ref'  => '../tests/outputs/issues/606/results.yaml',
               },

               {
                   'name' => 'CMakeLists.txt on Windows (lowercase file), #611',
                   'cd'   => '../tests/inputs/issues/611',
                   'args' => '.',
                   'ref'  => '../tests/outputs/issues/611/cmakelists.txt.yaml',
               },

               {
                   'name' => 'SCSS separate from Sass, #613',
                   'cd'   => '../tests/inputs/issues/613',
                   'args' => '.',
                   'ref'  => '../tests/outputs/issues/613/nav.scss.yaml',
               },

               {
                   'name' => 'sequence of Assembly filters, #619',
                   'cd'   => '../tests/inputs/issues/619',
                   'args' => '.',
                   'ref'  => '../tests/outputs/issues/619/RA.s.yaml',
               },

               {
                   'name' => 'GraphQL descriptions, #628',
                   'cd'   => '../tests/inputs/issues/628',
                   'args' => '.',
                   'ref'  => '../tests/outputs/issues/628/results.yaml',
               },

               {
                   'name' => 'diff with dir of excluded extensions, #625',
                   'cd'   => '../tests/inputs/issues/625',
                   'args' => '--diff old new',
                   'ref'  => '../tests/outputs/issues/625/results.yaml',
               },

               {
                   'name' => 'case insensitive --include-lang, #637',
                   'cd'   => '../tests/inputs/issues/637',
                   'args' => '--include-lang python,perl --follow-links A B',
                   'ref'  => '../tests/outputs/issues/637/straight_incl_lang.yaml',
               },

               {
                   'name' => 'case insensitive --include-lang --diff, #637',
                   'cd'   => '../tests/inputs/issues/637',
                   'args' => '--include-lang python,perl --follow-links --diff A B',
                   'ref'  => '../tests/outputs/issues/637/diff_incl_lang.yaml',
               },

               {
                   'name' => 'empty Unicode file w/only BOM, #644',
                   'cd'   => '../tests/inputs/issues/644',
                   'args' => 'UInt8.cs',
                   'ref'  => '../tests/outputs/issues/644/results.yaml',
               },

               {
                   'name' => '--no-recurse, #657',
                   'cd'   => '../tests/inputs/issues/657',
                   'args' => '--no-recurse .',
                   'ref'  => '../tests/outputs/issues/657/results.yaml',
               },

               {
                   'name' => '--csv-delimiter="|", #670',
                   'cd'   => '../tests/inputs/issues/670',
                   'args' => '--csv-delimiter="|" --exclude-lang=CSV hello.C hi.py',
                   'ref'  => '../tests/outputs/issues/670/results.yaml',
               },

               {
                   'name' => '--diff-list-files, #692',
                   'cd'   => '../tests/inputs/issues/692',
                   'args' => '--diff-list-files A.txt B.txt',
                   'ref'  => '../tests/outputs/issues/692/results.yaml',
               },

               {
                   'name' => 'comments in OCaml strings, #701',
                   'cd'   => '../tests/inputs/issues/701',
                   'args' => '--strip-str-comments demo.ml',
                   'ref'  => '../tests/outputs/issues/701/results.yaml',
               },

               {
                   'name' => '--only-count-files, #708',
                   'cd'   => '../tests/inputs/dd',
                   'args' => '--only-count-files .',
                   'ref'  => '../tests/outputs/issues/708/results.yaml',
               },

               {
                   'name' => '--diff-list-file w/unknown lang, #710',
                   'cd'   => '../tests/inputs/issues/710',
                   'args' => '--diff-list-file test_files.list',
                   'ref'  => '../tests/outputs/issues/710/results.yaml',
               },

               {
                   'name' => 'nondeterministic --diff, #712',
                   'cd'   => '../tests/inputs/issues/712',
                   'args' => "--include-lang='C' --by-file --diff dir1/ dir2/",
                   'ref'  => '../tests/outputs/issues/712/results.yaml',
               },

               {
                   'name' => '--hide-rate --yaml, #713',
                   'cd'   => '../tests/inputs/issues/713',
                   'args' => '--hide-rate --yaml .',
                   'ref'  => '../tests/outputs/issues/713/results.yaml',
               },

               {
                   'name' => '--include-content, #720',
                   'cd'   => '../tests/inputs/issues/720',
                   'args' => '--include-content=for --by-file ../../*.m',
                   'ref'  => '../tests/outputs/issues/720/results.yaml',
               },

                {
                    'name' => 'additive --not-match-f, #722',
                    'cd'   => '../tests/inputs/issues/722',
                    'args' => '--not-match-f lua --not-match-f 77 --by-file .',
                    'ref'  => '../tests/outputs/issues/722/results_1.yaml',
                },

                {
                    'name' => 'C# including autogenerated, #753',
                    'cd'   => '../tests/inputs/issues/753',
                    'args' => '.',
                    'ref'  => '../tests/outputs/issues/753/all.yaml',
                },

                {
                    'name' => '--exclude-list-file, #784',
                    'cd'   => '../tests/inputs/issues/784',
                    'args' => '--by-file --exclude-list-file=.cloc-ignore .',
                    'ref'  => '../tests/outputs/issues/784/results.yaml',
                },

                {
                    'name' => '--exclude-list-file, file path w/regex metacharacters, #785',
                    'cd'   => '../tests/inputs/issues/785',
                    'args' => '--exclude-list-file=.cloc-ignore .',
                    'ref'  => '../tests/outputs/issues/785/results.yaml',
                },

                {
                    'name' => '.inc as PHP, Pascal, or Fortran #781',
                    'cd'   => '../tests/inputs/issues/781',
                    'args' => '--by-file .',
                    'ref'  => '../tests/outputs/issues/781/results.yaml',
                },

                {
                    'name' => 'Java /* in string #804',
                    'cd'   => '../tests/inputs/issues/804',
                    'args' => 'infoSQL.java',
                    'ref'  => '../tests/outputs/issues/804/infoSQL.java.yaml',
                },

                {
                    'name' => 'comments in Java text blocks #805',
                    'cd'   => '../tests/inputs/issues/805',
                    'args' => 'text_block.java',
                    'ref'  => '../tests/outputs/issues/805/text_block.java.yaml',
                },

                {
                    'name' => 'Java text block start in comments #806',
                    'cd'   => '../tests/inputs/issues/806',
                    'args' => 'huffman.java',
                    'ref'  => '../tests/outputs/issues/806/results.yaml',
                },

                {
                    'name' => 'XML start block comment on line w/code #811',
                    'cd'   => '../tests/inputs/issues/811',
                    'args' => 'inline_comment.xml',
                    'ref'  => '../tests/outputs/issues/811/inline_comment.xml.yaml',
                },

                {
                    'name' => '"*/*", `*/*` in Go strings #816',
                    'cd'   => '../tests/inputs/issues/816',
                    'args' => '--strip-str-comments star_slash_star.go',
                    'ref'  => '../tests/outputs/issues/816/results.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T1)',
                   'cd'   => '../tests/inputs',
                   'args' => '--fullpath --not-match-f "^c.csv" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T1.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T2)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git --fullpath --not-match-f "^c.csv" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T2.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T3)',
                   'cd'   => '../tests/inputs',
                   'args' => '--fullpath --not-match-f "b/c.csv" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T3.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T4)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git --fullpath --not-match-f "b/c.csv" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T4.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T5)',
                   'cd'   => '../tests/inputs',
                   'args' => '--fullpath --not-match-d "^b" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T5.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T6)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git --fullpath --not-match-d "^b" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T6.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T7)',
                   'cd'   => '../tests/inputs',
                   'args' => '--fullpath --not-match-d "a/b" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T7.yaml',
                },

                {
                   'name' => '--fullpath issues/822 (github issue #822 T8)',
                   'cd'   => '../tests/inputs',
                   'args' => '--vcs git --fullpath --not-match-d "a/b" issues/822',
                   'ref'  => '../tests/outputs/issues/822/T8.yaml',
                },

                {
                   'name' => '--not-match-d with trailing slash (github issue #833)',
                   'cd'   => '../tests/inputs/issues/833',
                   'args' => '. --not-match-d="/foo/"',
                   'ref'  => '../tests/outputs/issues/833/results.yaml',
                },

                {
                   'name' => '--match-f with --no-recurse (github issue #851)',
                   'cd'   => '../tests/inputs/issues/851',
                   'args' => "--match-f '.lua\$' --no-recurse level_1",
                   'ref'  => '../tests/outputs/issues/851/results.yaml',
                },

                {
                   'name' => '--ignore-regex (github issues #862, #865, #868)',
                   'cd'   => '../tests/inputs/issues/862',
                   'args' => '--ignore-regex="C,Fortran 77|^\\s*([{};]|END)\\s*\$" *.f *.c',
                   'ref'  => '../tests/outputs/issues/862/results.yaml',
                },

                {
                   'name' => '--ignore-regex --diff (github issues #862, #865, #868)',
                   'cd'   => '../tests/inputs/issues/862',
                   'args' => '--ignore-regex="*|import" --diff a.py b.py',
                   'ref'  => '../tests/outputs/issues/862/diff_results.yaml',
                },

                # The filename tests/inputs/issues/898/irregular"file2.md
                # is not legal on Windows.  Only test it on Unix-like systems.
                {
                   'name' => '--by-file output for JSON/YAML with filenames having embedded quotes (#897, #898)',
                   'cd'   => '../tests/inputs/issues/898',
                   'args' => '--by-file .', # default is YAML
                   'ref'  => '../tests/outputs/issues/898/results.yaml',
                },

                {
                   'name' => '--percent (#886)',
                   'cd'   => '../tests/inputs/dd',
                   'args' => '--percent .',
                   'ref'  => '../tests/outputs/issues/886/results.yaml',
                },

                {
                   'name' => '--percent --by-file (#886)',
                   'cd'   => '../tests/inputs/dd',
                   'args' => '--percent --by-file .',
                   'ref'  => '../tests/outputs/issues/886/results_by_file.yaml',
                },

                {
                   'name' => 'Python docstring with embedded "#" (#906)',
                   'cd'   => '../tests/inputs/issues/906',
                   'args' => '--diff previous_version.py current_version.py',
                   'ref'  => '../tests/outputs/issues/906/results.yaml',
                },

                {
                   'name' => 'nested archives (#974)',
                   'cd'   => '../tests/inputs/issues/974',
                   'args' => 'nested.tar.gz',
                   'ref'  => '../tests/outputs/issues/974/nested.yaml',
                },

                {
                   'name' => 'directory named like archive (#977)',
                   'cd'   => '../tests/inputs/issues/977',
                   'args' => 'foo.tar.gz',
                   'ref'  => '../tests/outputs/issues/977/results.yaml',
                },

                {
                   'name' => 'contents of a .gem file',
                   'cd'   => '../tests/inputs',
                   'args' => 'hello-0.0.0.gem', # .tar.gz inside .tar.gz
                   'ref'  => '../tests/outputs/hello-0.0.0.gem.yaml',
                },

                {
                   'name' => 'Swift regex bomb #998',
                   'cd'   => '../tests/inputs/issues/998',
                   'args' => 'nested_comments.swift',
                   'ref'  => '../tests/outputs/issues/998/result.yaml',
                },

                {
                   'name' => 'Chinese filename #1012',
                   'cd'   => '../tests/inputs/issues/1012',
                   'args' => '测试.py',
                   'ref'  => '../tests/outputs/issues/1012/results.yaml',
                },

            );

my $ON_WINDOWS = 0;
   $ON_WINDOWS = 1 if ($^O =~ /^MSWin/) or ($^O eq "Windows_NT");
if ($ON_WINDOWS and $ENV{'SHELL'}) {
    if ($ENV{'SHELL'} =~ m{^/}) {
        $ON_WINDOWS = 0;  # make Cygwin look like Unix
    } else {
        $ON_WINDOWS = 1;  # MKS defines $SHELL but still acts like Windows
    }
}
my $ON_MINGW64 = 0; # git-bash on Windows has special needs
if (!$ON_WINDOWS and defined $ENV{'SSH_ASKPASS'} and $ENV{'SSH_ASKPASS'} =~ m{^/mingw64/}) {
    $ON_MINGW64 = 1;
}

# Special cases:

# 132: Create test input which needs data not in the git repo.
# Silently fail if file/dir already exists.
mkdir "../tests/inputs/issues/132/ignore_git";
cp    "../tests/inputs/hi.py", "../tests/inputs/issues/132/ignore_git/";

# 898
make_898_weird_filename() unless $ON_WINDOWS;

# Issues #540, #544 regarding case preservation on file systems
# that are case insensitive:  git issues a warning about the
# link hello.f -> Hello.f.  Per https://github.com/mitchblank,
# remove it from git and make it at runtime.
my $work_dir = getcwd;
chdir( "../tests/inputs/issues/540/" );
symlink("Hello.f", "hello.f");
chdir( $work_dir );

my $missing_dir = "../tests/inputs/issues/482/B";
if (!-d $missing_dir) {
    mkdir $missing_dir;
}

my $Verbose = 0;

my $results = 'results.yaml';
my $cloc    = "$work_dir/../cloc";                 # all-purpose version
   $cloc    = "$work_dir/cloc" if defined $opt{u}; # Unix-tuned version
my $Run = "$cloc --quiet --yaml --out $results ";
foreach my $t (@Tests) {
    if ($t->{'name'} =~ /#898/ and $ON_WINDOWS) {
        print "Skipping test $t->{'name'} on Windows.\n";
        next;
    }
    chdir($t->{'cd'}) if defined $t->{'cd'};
    print "Run  dir= ", cwd(), "\n" if $Verbose;
    print  $Run . $t->{'args'} if $Verbose;
    system($Run . $t->{'args'});
    ok(-e $results, $t->{'name'} . " created output");
    my %this = load_yaml($results);
    unlink $results unless $Verbose;
    chdir($work_dir) if defined $t->{'cd'};
    print "Load dir= ", cwd(), "\n" if $Verbose;
    my %ref  = load_yaml($t->{'ref'});

#   my $REF = LoadFile($t->{'ref'});  # using official YAML module
#   is_deeply($REF , \%this, $t->{'name'} . " results match");

#   use Data::Dumper;
#   print Dumper(\%ref);
#   print Dumper(\%this);

    is_deeply(\%ref, \%this, $t->{'name'} . " results match");
}

# Issue #967: --fmt with --by-percent emitted "Use of uninitialized value"
# warnings and zeroed counts because the JSON it round-trips uses
# blank_pct/comment_pct/code_pct keys that print_format_n didn't read.
# A related defect: --by-percent=cm divided by zero whenever any entry
# had code+comment == 0 (e.g. tests/inputs/issues/644/UInt8.cs).
{
    chdir("../tests/inputs/dd");
    my $stderr_file = "$work_dir/by_percent_fmt_stderr.txt";
    my $stdout_file = "$work_dir/by_percent_fmt_stdout.txt";
    my $cmd = "$cloc --fmt=4 --by-percent=cm . > $stdout_file 2> $stderr_file";
    system($cmd);
    chdir($work_dir);
    my $stderr = do { local (@ARGV, $/) = $stderr_file; <> } // "";
    my $stdout = do { local (@ARGV, $/) = $stdout_file; <> } // "";
    unlink $stderr_file, $stdout_file unless $Verbose;
    unlike($stderr, qr/Use of uninitialized value/,
           "issue #967: --fmt=4 --by-percent=cm emits no uninitialized warnings");
    like($stdout, qr/\d+\.\d+/,
         "issue #967: --fmt=4 --by-percent=cm produces non-zero output");
}

# Division-by-zero regression in --by-percent=cm when any entry has
# code+comment == 0. Run against the full tests/inputs corpus, which
# contains tests/inputs/issues/644/UInt8.cs (code=0, comment=0, blank=1).
# Also assert that the empty-content file shows 0.00 for all three
# percentage columns (rather than crashing or showing NaN/uninit).
{
    foreach my $fmt (qw(3 4)) {
        my $stderr_file = "$work_dir/dz_fmt${fmt}_stderr.txt";
        my $stdout_file = "$work_dir/dz_fmt${fmt}_stdout.txt";
        my $cmd = "$cloc --fmt=$fmt --by-percent=cm ../tests/inputs"
                . " > $stdout_file 2> $stderr_file";
        system($cmd);
        my $stderr = do { local (@ARGV, $/) = $stderr_file; <> } // "";
        my $stdout = do { local (@ARGV, $/) = $stdout_file; <> } // "";
        unlink $stderr_file, $stdout_file unless $Verbose;
        unlike($stderr, qr/Illegal division by zero/,
               "no division-by-zero with --fmt=$fmt --by-percent=cm");
        # The line for issues/644/UInt8.cs (code=0, comment=0, blank=1)
        # must show 0.00 across all three percentage columns.
        my ($empty_line) = grep { /issues\/644\/UInt8\.cs/ } split /\n/, $stdout;
        like($empty_line // "", qr/\b0\.00\b.*\b0\.00\b.*\b0\.00\b/,
             "--fmt=$fmt --by-percent=cm: empty file shows 0.00/0.00/0.00");
    }
}

# SUM row regression: with --fmt and --by-percent, the SUM line must show
# aggregate percentages (computed from total counts), not the sum of
# per-row percentages. Compare against the non-fmt text path which
# already produces the correct aggregate.
{
    my $baseline_file = "$work_dir/sum_baseline.txt";
    system("$cloc --by-percent=cm ../tests/inputs > $baseline_file 2>/dev/null");
    my $baseline = do { local (@ARGV, $/) = $baseline_file; <> } // "";
    unlink $baseline_file unless $Verbose;
    my ($baseline_sum) = grep { /^SUM:\s/ } split /\n/, $baseline;
    my @baseline_pct = $baseline_sum =~ /(\d+\.\d{2})/g;

    foreach my $fmt (qw(1 2 3 4 5)) {
        my $out_file = "$work_dir/sum_fmt${fmt}.txt";
        system("$cloc --fmt=$fmt --by-percent=cm ../tests/inputs"
             . " > $out_file 2>/dev/null");
        my $stdout = do { local (@ARGV, $/) = $out_file; <> } // "";
        unlink $out_file unless $Verbose;
        my ($sum_line) = grep { /^SUM\b/ } split /\n/, $stdout;
        my @fmt_pct = $sum_line =~ /(\d+\.\d{2})/g;
        # Each format's SUM should contain the three baseline aggregate
        # percentages somewhere in the row. Format 2/4/5 also have a Total
        # column appended; format 1/3 do not. We assert the first three
        # blank/comment/code aggregates match the baseline.
        is_deeply([@fmt_pct[0..2]], [@baseline_pct[0..2]],
                  "--fmt=$fmt --by-percent=cm: SUM row uses aggregate, not sum-of-percentages");
    }
}

# --total: adds a Total column (sum of blank, comment, code) to each
# language/file row and to the SUM row, across output styles.
{
    chdir("../tests/inputs/dd");
    my $out_file = "$work_dir/total.yaml";
    my $cmd = "$cloc --quiet --hide-rate --total --yaml --out $out_file .";
    system($cmd);
    chdir($work_dir);
    my %total_counts = load_yaml($out_file);
    unlink $out_file unless $Verbose;
    my $ok_total = 1;
    foreach my $lang (keys %total_counts) {
        my %fields = %{$total_counts{$lang}};
        next unless defined $fields{'code'};   # skip non-language sections
        my $sum = $fields{'blank'} + $fields{'comment'} + $fields{'code'};
        $ok_total = 0 if $fields{'total'} != $sum;
    }
    ok($ok_total, "--total yaml: every total equals blank+comment+code");
}

{
    chdir("../tests/inputs/dd");
    my $out_file = "$work_dir/total.txt";
    system("$cloc --quiet --hide-rate --total --out $out_file .");
    chdir($work_dir);
    my $stdout = do { local (@ARGV, $/) = $out_file; <> } // "";
    unlink $out_file unless $Verbose;
    like($stdout, qr/\bTotal\s*$/m, "--total txt: Total column header present");
    my $rows_ok = 1;
    foreach my $line (split /\n/, $stdout) {
        # data and SUM rows end with: blank comment code total
        next unless $line =~ /(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s*$/;
        my ($b, $c, $co, $t) = ($1, $2, $3, $4);
        $rows_ok = 0 if $t != $b + $c + $co;
    }
    ok($rows_ok, "--total txt: row totals equal blank+comment+code");
}

{
    chdir("../tests/inputs/dd");
    my $out_file = "$work_dir/no_total.txt";
    system("$cloc --quiet --hide-rate --out $out_file .");
    chdir($work_dir);
    my $stdout = do { local (@ARGV, $/) = $out_file; <> } // "";
    unlink $out_file unless $Verbose;
    unlike($stdout, qr/Total/, "default txt output has no Total column");
}

{
    chdir("../tests/inputs/dd");
    my $out_file = "$work_dir/total.json";
    system("$cloc --quiet --hide-rate --total --json --out $out_file .");
    chdir($work_dir);
    my $stdout = do { local (@ARGV, $/) = $out_file; <> } // "";
    unlink $out_file unless $Verbose;
    like($stdout, qr/"total":\s*\d+/, "--total json: total field present");
}

{
    my $csv = `$cloc --quiet --csv --by-percent=cm --total ../tests/inputs/hi.py`;
    like($csv, qr/^1,Python,30\.77,84\.62,15\.38,17$/m,
         "--csv --by-percent=cm: total follows the code percentage");

    my $md = `$cloc --quiet --md --by-percent=t --total ../tests/inputs/hi.py`;
    like($md, qr/^Python\|1\|100\.00\|100\.00\|100\.00\|17$/m,
         "--md --by-percent=t: total follows the code percentage");

    my $csv_no_total = `$cloc --quiet --csv --by-percent=cm ../tests/inputs/hi.py`;
    like($csv_no_total, qr/^1,Python,30\.77,84\.62,15\.38$/m,
         "--csv --by-percent=cm: no empty field after code");

    my $md_no_total = `$cloc --quiet --md --by-percent=t ../tests/inputs/hi.py`;
    like($md_no_total, qr/^Python\|1\|100\.00\|100\.00\|100\.00$/m,
         "--md --by-percent=t: no separator after code");

    my $by_file = `$cloc --quiet --csv --by-file --by-percent=cm ../tests/inputs/hi.py`;
    like($by_file, qr/^Python,.*hi\.py,30\.77,84\.62,15\.38$/m,
         "--csv --by-file --by-percent=cm: no empty field after code");

    my $both = `$cloc --quiet --csv --by-percent=cm --total ../tests/inputs/hi.py ../tests/inputs/hi.mojo`;
    like($both, qr/^files,language,blank,comment,code,total,/m,
         "--csv --by-percent=cm: total header follows code");
    like($both, qr/^2,SUM,29\.63,81\.48,18\.52,35$/m,
         "--csv --by-percent=cm: SUM total follows code");
}

{
    chdir("../tests/inputs/dd");
    my $f1 = "$work_dir/total_r1.txt";
    my $f2 = "$work_dir/total_r2.txt";
    system("$cloc --quiet --hide-rate --total --out $f1 .");
    system("$cloc --quiet --hide-rate --total --out $f2 .");
    my $sum_out = "$work_dir/total_sum.txt";
    system("$cloc --quiet --hide-rate --sum-reports --total --out $sum_out $f1 $f2");
    chdir($work_dir);
    # --sum-reports writes two files: one by language, one by report file
    my $stdout = do { local (@ARGV, $/) = "$sum_out.lang"; <> } // "";
    unlink $f1, $f2, "$sum_out.lang", "$sum_out.file" unless $Verbose;
    like($stdout, qr/^SUM:\s+\d+\s+\d+\s+\d+\s+\d+\s+\d+\s*$/m,
         "--sum-reports can combine reports made with --total");
}

# A --diff report names a file with a quote in it the way a count report
# does, so the JSON and YAML stay valid: 0x2b for a double quote in
# JSON, 0x27 for a single quote in YAML.
SKIP: {
    skip "needs POSIX file names", 2 if $ON_WINDOWS;
    my $dir = tempdir(TMPDIR => 1, CLEANUP => 1);
    foreach my $side ('a', 'b') {
        mkdir "$dir/$side" or die "Cannot make $dir/$side: $!";
        foreach my $name ('say "hi".c', "it's.c") {
            open my $fh, '>', "$dir/$side/$name" or die "Cannot write $name: $!";
            print {$fh} "int $side;\n";   # differ, so not duplicates
            print {$fh} "int c;\n" if $side eq 'b' and $name =~ /say/;
            close $fh;
        }
    }
    my $json = cloc_output('--diff', '--by-file', '--json', "$dir/a", "$dir/b");
    like($json, qr/"[^"\n]*say 0x2bhi0x2b\.c" : \{/,
         "--diff --json: a double quote in a file name becomes 0x2b");
    my $yaml = cloc_output('--diff', '--by-file', '--yaml', "$dir/a", "$dir/b");
    like($yaml, qr/'[^'\n]*it0x27s\.c' :/,
         "--diff --yaml: a single quote in a file name becomes 0x27");
}

# CSV reports quote a file name that would otherwise split into two
# columns, as RFC 4180 does.
SKIP: {
    skip "needs POSIX file names", 4 if $ON_WINDOWS;
    my $dir = tempdir(TMPDIR => 1, CLEANUP => 1);
    foreach my $side ('a', 'b') {
        mkdir "$dir/$side" or die "Cannot make $dir/$side: $!";
        foreach my $name ('x,y.c', 'say "hi".c', 'xx;y.c') {
            open my $fh, '>', "$dir/$side/$name" or die "Cannot write $name: $!";
            print {$fh} "int $side;\n", "int c;\n" x length $name;
            close $fh;
        }
    }
    my $csv = cloc_output('--by-file', '--csv', "$dir/a");
    like($csv, qr/^C,"[^"\n]*x,y\.c",0,0,6$/m,
         "--csv: a file name with a comma is quoted");
    like($csv, qr/^C,"[^"\n]*say ""hi""\.c",0,0,11$/m,
         "--csv: quotes in a file name are doubled");
    $csv = cloc_output('--by-file', '--csv-delimiter=;', "$dir/a");
    like($csv, qr/^C;"[^"\n]*x;y\.c";0;0;7$/m,
         "--csv-delimiter: a file name with the delimiter is quoted");
    $csv = cloc_output('--diff', '--by-file', '--csv', "$dir/a", "$dir/b");
    like($csv, qr/^"[^"\n]*x,y\.c", /m,
         "--diff --csv: a file name with a comma is quoted");
}

# A backslash in a file name has to be escaped for JSON to stay valid,
# and --fmt, which reads that JSON back, has to print it once.
SKIP: {
    skip "needs POSIX file names", 3 if $ON_WINDOWS;
    my $dir = tempdir(TMPDIR => 1, CLEANUP => 1);
    foreach my $side ('a', 'b') {
        mkdir "$dir/$side" or die "Cannot make $dir/$side: $!";
        open my $fh, '>', "$dir/$side/w\\x.c" or die "Cannot write: $!";
        print {$fh} "int $side;\n";
        close $fh;
    }
    my $json = cloc_output('--by-file', '--json', "$dir/a");
    like($json, qr/"[^"\n]*w\\\\x\.c" :\{/,
         "--json: a backslash in a file name is escaped");
    $json = cloc_output('--diff', '--by-file', '--json', "$dir/a", "$dir/b");
    like($json, qr/"[^"\n]*w\\\\x\.c" : \{/,
         "--diff --json: a backslash in a file name is escaped");
    my $txt = cloc_output('--fmt=3', "$dir/a");
    like($txt, qr/a\/w\\x\.c /, "--fmt prints a backslash in a file name once");
}

# The list of ignored files needs the same care with file names.
SKIP: {
    skip "needs POSIX file names", 2 if $ON_WINDOWS;
    my $dir = tempdir(TMPDIR => 1, CLEANUP => 1);
    foreach my $name ('w\\x.zzz', 'x,y.zzz') {
        open my $fh, '>', "$dir/$name" or die "Cannot write $name: $!";
        print {$fh} "a\n";
        close $fh;
    }
    cloc_output("--ignored=$dir/ignored.json", '--json', $dir);
    my $json = do { local (@ARGV, $/) = "$dir/ignored.json"; <> };
    like($json, qr/w\\\\x\.zzz"/, "--ignored --json: a backslash is escaped");
    cloc_output("--ignored=$dir/ignored.csv", '--csv', $dir);
    my $csv = do { local (@ARGV, $/) = "$dir/ignored.csv"; <> };
    like($csv, qr/^"[^"\n]*x,y\.zzz",/m,
         "--ignored --csv: a file name with a comma is quoted");
}

# --use-sloccount must not give a shell a file name to parse.  Stand-ins
# for the SLOCCount programs are enough to reach that code.
SKIP: {
    skip "needs a POSIX shell", 2 if $ON_WINDOWS;
    my $bin = tempdir(TMPDIR => 1, CLEANUP => 1);
    open my $fh, '>', "$bin/c_count" or die "Cannot write $bin/c_count: $!";
    # cloc probes for c_count with an argument; then it pipes in a file.
    print {$fh} "#!/bin/sh\n",
                "[ \$# -gt 0 ] && exit 0\n",
                "n=\$(grep -c . )\n",
                "echo \"\$n -\"\n";
    close $fh;
    chmod 0755, "$bin/c_count";

    my $dir    = tempdir(TMPDIR => 1, CLEANUP => 1);
    my $marker = 'cloc_ran_a_file_name';
    open $fh, '>', "$dir/q'\$(touch $marker)'.c" or die "Cannot write: $!";
    print {$fh} "int a;\n\nint b;\n";
    close $fh;

    local $ENV{PATH} = "$bin:$ENV{PATH}";
    chdir $dir or die "Cannot enter $dir: $!";
    # hide cloc's "Using c_count ..." notice
    open my $stderr, '>&', \*STDERR or die "Cannot save STDERR: $!";
    open STDERR, '>', File::Spec->devnull() or die "Cannot redirect STDERR: $!";
    my $yaml = cloc_output('--use-sloccount', '--yaml', '.');
    open STDERR, '>&', $stderr or die "Cannot restore STDERR: $!";
    chdir $work_dir or die "Cannot return to $work_dir: $!";
    ok(!-e "$dir/$marker", "--use-sloccount: a file name is not run as a command");
    like($yaml, qr/^\s*code:\s*2\s*$/m, "--use-sloccount: the file is still counted");
}

# The row order for diff reports should reflect the total code lines, not
# the memory addresses of the per-file or per-language count hashes.
{
    my $dir = tempdir(TMPDIR => 1, CLEANUP => 1);
    my @examples = (
        ['few.c', 'int v', 2],
        ['middle.js', 'const v', 5],
        ['many.py', 'v', 9],
    );
    for my $side ('before', 'after') {
        mkdir "$dir/$side" or die "Cannot make $dir/$side: $!";
        for my $example (@examples) {
            my ($file, $prefix, $lines) = @$example;
            open my $fh, '>', "$dir/$side/$file" or die "Cannot write $file: $!";
            for my $n (1 .. ($side eq 'before' ? 1 : $lines)) {
                print {$fh} "$prefix$n = $n;\n";
            }
            close $fh;
        }
    }
    my @paths = ("$dir/before", "$dir/after");
    my @order = ('Python', 'JavaScript', 'C');
    my $csv = cloc_output('--hide-rate', '--diff', '--csv', @paths);
    is_deeply([$csv =~ /^(Python|JavaScript|C),/mg], \@order, '--diff --csv sorts by total code lines');
    my $md = cloc_output('--hide-rate', '--diff', '--md', @paths);
    is_deeply([$md =~ /^(Python|JavaScript|C)\|/mg], \@order, '--diff --md sorts by total code lines');
    my $xml = cloc_output('--hide-rate', '--diff', '--xml', @paths);
    for my $status (qw(same modified added removed)) {
        my ($section) = $xml =~ m{<$status>(.*?)</$status>}s;
        is_deeply([($section // '') =~ /<language name="([^"]+)"/g], \@order,
                  "--diff --xml sorts $status rows by total code lines");
    }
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
sub cloc_output { # {{{1
    # Run cloc with these arguments, without a shell; return its output.
    my (@args) = @_;
    open my $fh, '-|', $^X, $cloc, '--quiet', @args or die "Cannot run $cloc: $!";
    my $output = do { local $/; <$fh> };
    close $fh;
    return $output // '';
} # 1}}}
sub make_898_weird_filename { # {{{1
    my $parent_dir = "../tests/inputs/issues/898";
    if (!-d $parent_dir) {
        print "Cannot find $parent_dir, skipping test 898.\n";
        return 0;
    }
    my $weird_filename = 'irregular"file2.md';
    my $content = <<'EOF';
---
id: 5dc174fcf86c76b9248c6eb3
title: Step 3
challengeType: 0
dashedName: step-2
demoType: onLoad                                                                                                                 ---

# --description--

In this workshop, you will learn how to work with basic HTML elements like
headings.

EOF
    open OUT , ">$parent_dir/$weird_filename" or die "Cannot write to  $weird_filename : $!";
    print OUT $content;
    close OUT;

    return 1;
} # 1}}}
