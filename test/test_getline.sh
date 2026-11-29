#!/usr/bin/env bash
# CLI getline tests
# go through all control

# Magic line must be first in script (see README.md)
s="$_" ; . ./lib.sh || if [ "$s" = $0 ]; then exit 0; else return 0; fi

fspec=$dir/spec.cli

cat > $fspec <<EOF
  prompt="cli> ";              # Assignment of prompt
  comment="#";                 # Same comment as in syntax
  treename="example";          # Name of syntax (used when referencing)

  Theodoric the bold;
  chief of sea-warriors;
  ruled over;{the shores of the Hreiðsea;}
EOF

newtest "$cligen_file -f $fspec"

newtest "^abdeik"
expectpart "$(echo -n "r	c				" | $cligen_file -f $fspec 2>&1)" 0 "chief of sea-warriors"

newtest "^h"
expectpart "$(echo -n "ruled over the" | $cligen_file -f $fspec 2>&1)" 0 "ruled over"

newtest "<esc>b,^f"
expectpart "$(echo -n "ruled over theb" | $cligen_file -f $fspec 2>&1)" 0 "ruled over the"

newtest "<esc>f,^f"
expectpart "$(echo -n "ruled over thebf" | $cligen_file -f $fspec 2>&1)" 0 "ruled over the"

# up
newtest "^p"
expectpart "$(echo -n "ruled over the" | $cligen_file -f $fspec 2>&1)" 0 "ruled over the"

newtest "ANSI arrows up"
expectpart "$(echo -n "ruled[A over the" | $cligen_file -f $fspec 2>&1)" 0 "ruled over the"

# down
newtest "^pn"
expectpart "$(echo -n "ruledTheo				" | $cligen_file -f $fspec)" 0 "Theodoric the bold "

newtest "ANSI arrows up/down"
expectpart "$(echo -n "ruledTheo[A[A	[B			" | $cligen_file -f $fspec)" 0 "Theodoric the bold "

newtest "^ut"
expectpart "$(echo -n "the Theodorcib		bold" | $cligen_file -f $fspec)" 0 ""

newtest "^Y line scroll"
expectpart "$(echo -n "ruled over the shores of the Hreiðsea" | $cligen_file -s 1 -f $fspec)" 0 "the shores of the Hreisea"

newtest "^Y page scroll"
expectpart "$(echo -n "ruled over the shores of the Hreiðsea" | $cligen_file -s 0 -f $fspec)" 0 "the shores of the Hreisea"

newtest "search ^R"
expectpart "$(echo -n "Theodoric ruledTheo 		" | $cligen_file -f $fspec)" 0 "Theodoric the bold"

newtest "search ^R^S"
expectpart "$(echo -n "Theojfforic123TheodoricTheosdajvTheo 		" | $cligen_file -f $fspec)" 0 "Theodoric the bold"

newtest "^W"
expectpart "$(echo -n "TheodoricThe			" | $cligen_file -f $fspec)" 0 "Theodoric the bold"

# XXX No functional tests
newtest "ANSI arrows right/left/del"
expectpart "$(echo -n "Theodoric [A[B[C[D[3			" | $cligen_file -f $fspec  2>&1)" 0 "Theodoric" "chief"

# A line that is no command is shown as it was when entered
newtest "ANSI home/end"
expectpart "$(printf 'ope over\033[Hn\033[F the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "ANSI home/end, as ESC [ 1 ~ and ESC [ 4 ~"
expectpart "$(printf 'ope over\033[1~n\033[4~ the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "ANSI home/end, as ESC [ 7 ~ and ESC [ 8 ~"
expectpart "$(printf 'ope over\033[7~n\033[8~ the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "ANSI home/end, application cursor keys"
expectpart "$(printf 'ope over\033OHn\033OF the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "ANSI del"
expectpart "$(printf 'nope xover\033[D\033[D\033[D\033[D\033[D\033[3~\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over": Unknown command'

newtest "ANSI ctrl-left/right"
expectpart "$(printf 'nope ver the\033[1;5D\033[1;5Do\033[1;5CX\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over Xthe": Unknown command'

newtest "ANSI alt-left/right"
expectpart "$(printf 'nope ver the\033[1;3D\033[1;3Do\033[1;3CX\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over Xthe": Unknown command'

# Back two words and delete one forward, then put it back at the end
newtest "<esc>d,^y"
expectpart "$(printf 'nope the over\033b\033b\033d\005\031\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope overthe": Unknown command'

newtest "ANSI ctrl-del"
expectpart "$(printf 'nope the over\033b\033b\033[3;5~\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over": Unknown command'

newtest "<esc>d at end of line"
expectpart "$(printf 'nope over\033d the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "<esc>backspace"
expectpart "$(printf 'nope over xxx\033\177the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "<esc>^h"
expectpart "$(printf 'nope over xxx\033\010the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "<esc>. last word of the previous line"
expectpart "$(printf 'nope over the  \nmore \033.\n' | $cligen_file -f $fspec 2>&1)" 0 '"more the": Unknown command'

newtest "<esc>. in the middle of a line, with the history moved"
expectpart "$(printf 'first one\nnope over the\n\020\020\016\025more  now\002\002\002\002\033_\n' | $cligen_file -f $fspec 2>&1)" 0 '"more the now": Unknown command'

newtest "<esc>. with no previous line"
expectpart "$(printf 'nope\033. over\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over": Unknown command'

newtest "^_ undo a deleted word"
expectpart "$(printf 'nope over the\027\037\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

# First what was typed last, in one go, and then the delete before it
newtest "^_ undo twice"
expectpart "$(printf 'nope\027over\037\037 the\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope the": Unknown command'

newtest "^_ undo a killed line, cursor where it was"
expectpart "$(printf 'nope the\002\002\002\013\037over \n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

newtest "^_ undo completion"
expectpart "$(printf 'Theo\t\037x\n' | $cligen_file -f $fspec 2>&1)" 0 '"Theox": Unknown command'

newtest "^_ with nothing to undo"
expectpart "$(printf '\037nope\037\037 over\n' | $cligen_file -f $fspec 2>&1)" 0 '"over": Unknown command'

# Nothing of a sequence that has no meaning ends up in the line
newtest "ANSI sequences without meaning"
expectpart "$(printf 'nope\033[5~ over\033[2;5~ the\033[1;2P\n' | $cligen_file -f $fspec 2>&1)" 0 '"nope over the": Unknown command'

# XXX: does not work "ruled over the shores of the Hreiðsea"
newtest "UTF-8: UTF-2"
expectpart "$(echo -n "ruled over the shores of the Hreiðsea" | $cligen_file -f $fspec -u 2>&1)" 0 "ruled over the shores of the Hrei" "ð"

newtest "UTF-8: UTF-3/4"
expectpart "$(echo -n "𤭢 € ¢" | $cligen_file -f $fspec -u 2>&1)" 0 "𤭢" "€" "¢" "Unknown command"

newtest "exit"
expectpart "$(echo -n "Theodoric the bold" | $cligen_file -f $fspec 2>&1)" 0 "Theodoric the bold"

newtest "endtest"
endtest

rm -rf $dir
