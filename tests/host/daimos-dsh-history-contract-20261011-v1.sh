#!/bin/sh
# Bounded source-contract check; v5 uses a discardable packed cache.
set -eu
: "${DAIMOS_REPO:?set DAIMOS_REPO}"
src=$DAIMOS_REPO/userland/dsh/dsh_interactive.c
[ -r "$src" ]
awk '
 /#define DSH_HISTORY_MAX 16U/ { slots=1 }
 /#define DSH_HISTORY_BUDGET 512U/ { words=1 }
 /dsh_heap_try\(words \+ 2U\)/ { optional=1 }
 /dsh_history_discard\(void\)/ { discard=1 }
 /dsh_history_get\(unsigned int index,/ { load=1 }
 /dsh_history_add\(\);/ { add=1 }
 /SYS_O_RDWR \| SYS_O_CREAT \| SYS_O_APPEND/ { append=1 }
 /u_text_getpacked\(reader,words,DSH_LINE_MAX_WORDS\)/ { native=1 }
 /write_rc = dsys_write_words\(fd,rec,SYS_WRITE_RECORD_APPEND\|count\)/ { full=1 }
 /close_rc = dsh_fd_close\(fd\)/ { closed=1 }
 /write_rc != \(int\)count \|\| close_rc != 0/ { warn=1 }
 /n!=U_TEXT_EOF/ { tail=1 }
 /HISTFILE DAMAGED; VALID PREFIX LOADED/ { notice=1 }
 END { if (slots && words && optional && discard && load && add && append && native && full && closed && warn && tail && notice)
     print "DSH 512-word discardable history contract PASS";
   else exit 1 }
' "$src"
grep -F 'dsh_history_path.len - 1U' "$src" >/dev/null
