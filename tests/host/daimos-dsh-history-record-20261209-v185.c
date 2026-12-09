/* Exercise production history and production S6REC parsing against a
 * deterministic descriptor backend. Unknown publication is tested with
 * and without the record actually reaching the file. */
#define HISTORY_TEST_ENTRY history_cache_regression
#include "daimos-dsh-history-cache-20261206-v5.c"
#include <string.h>

static void reset(void)
{
        dsh_history_discard();
        dsh_history_persistent=DSH_HISTORY_CHECK;
        dsh_s6_clear(&dsh_history_path);
        (void)dsh_s6_append(&dsh_history_path,'H');
        file_size=file_pos=0U;budget=1000U;active=0;refuse_close=0;
        fail_write=fail_open=fail_read=fail_seek=0U;
        unknown_write=short_write=0;
        warnings=write_calls=read_calls=0U;last_warning=0;
}

static int message(const char *text)
{
        return last_warning && strcmp(last_warning,text)==0;
}

static int unknown(int committed)
{
        unsigned int size;
        reset();record(12U,1U);
        unknown_write=committed?1:-1;
        record(180U,2U);
        size=3U+(committed?31U:0U);
        if(file_size!=size || write_calls!=2U ||
           dsh_history_persistent!=DSH_HISTORY_BLOCKED || active ||
           !message("DSH: HISTFILE OUTCOME UNKNOWN; WRITES DISABLED") ||
           !recall(0U,180U,2U)) return 0;
        unknown_write=0;
        record(6U,3U);
        dsh_history_discard();
        if(!recall(0U,committed?180U:12U,committed?2U:1U)) return 0;
        budget=0U;record(6U,4U);
        return file_size==size && write_calls==2U && !used && !active &&
               dsh_history_persistent==DSH_HISTORY_BLOCKED;
}

int main(void)
{
        unsigned int i,size,scans;
        struct dsh_line line;
        if(history_cache_regression()) return 1;
        reset();
        /* Exactly one 31-word request for the largest accepted line. */
        record(180U,4U);scans=read_calls;
        if(write_calls!=1U || file_size!=31U || active || !scans ||
           dsh_history_persistent!=DSH_HISTORY_READY ||
           file_words[0]!=(DSH_HISTORY_S6REC_TEXT|180UL)) return 2;
        record(6U,5U);
        if(write_calls!=2U || file_size!=33U || read_calls!=scans) return 3;
        if(!unknown(0) || !unknown(1)) return 4;
        reset();record(6U,1U);fail_write=1U;record(6U,2U);
        if(write_calls!=2U || file_size!=2U || active ||
           dsh_history_persistent!=DSH_HISTORY_READY ||
           !message("DSH: HISTFILE WRITE FAILED") || !recall(0U,6U,2U)) return 5;
        fail_write=0U;record(6U,3U);dsh_history_discard();
        if(write_calls!=3U || file_size!=4U || !recall(0U,6U,3U) || !recall(1U,6U,1U)) return 6;
        /* Preexisting valid prefix followed by an incomplete record.
         * A first write, even without any earlier recall, must not extend it. */
        reset();record(6U,7U);dsh_history_discard();
        file_words[file_size++]=DSH_HISTORY_S6REC_TEXT|18UL;
        file_words[file_size++]=0123456701234UL;
        size=file_size;dsh_history_persistent=DSH_HISTORY_CHECK;
        record(6U,8U);
        if(file_size!=size || write_calls!=1U || active ||
           dsh_history_persistent!=DSH_HISTORY_PREFIX ||
           !message("DSH: HISTFILE DAMAGED; VALID PREFIX LOADED") ||
           !recall(0U,6U,8U) || !recall(1U,6U,7U)) return 7;
        record(6U,9U);
        if(!recall(1U,6U,8U) || !recall(2U,6U,7U)) return 8;
        dsh_history_discard();budget=0U;record(180U,10U);
        if(write_calls!=1U || file_size!=size || !recall(0U,6U,7U) ||
           dsh_history_get(1U,&line) || used) return 9;
        /* Discovery by recall before any write has the same policy. */
        dsh_history_persistent=DSH_HISTORY_CHECK;
        if(!recall(0U,6U,7U) || dsh_history_persistent!=DSH_HISTORY_PREFIX) return 10;
        record(6U,11U);if(write_calls!=1U || file_size!=size) return 11;
        reset();fail_seek=1U;record(6U,1U);
        if(write_calls || active || dsh_history_persistent!=DSH_HISTORY_BLOCKED ||
           !message("DSH: HISTFILE CHECK FAILED")) return 12;
        reset();fail_read=1U;record(6U,1U);
        if(write_calls || active || dsh_history_persistent!=DSH_HISTORY_PREFIX) return 13;
        reset();short_write=1;record(12U,1U);short_write=0;
        dsh_history_discard();record(6U,2U);
        if(write_calls!=1U || active || dsh_history_persistent!=DSH_HISTORY_BLOCKED) return 14;
        reset();refuse_close=1;record(6U,1U);
        if(write_calls!=1U || !active || dsh_history_persistent!=DSH_HISTORY_BLOCKED) return 15;
        refuse_close=0;if(dsh_fd_close(3)) return 16;
        dsh_history_discard();record(6U,2U);
        if(write_calls!=1U || file_size!=2U || active) return 17;
        /* The first open may fail transiently; later attempts must validate. */
        reset();fail_open=1U;record(6U,1U);fail_open=0U;record(6U,2U);
        if(write_calls!=1U || file_size!=2U || active || !read_calls) return 18;
        /* Simulate a cooperating independent writer between local calls.
         * Append ignores the descriptor cursor; no suffix retry or rescan. */
        reset();record(6U,1U);scans=read_calls;
        file_words[file_size++]=DSH_HISTORY_S6REC_TEXT|6UL;
        file_words[file_size++]=0222222222222UL;
        record(6U,3U);
        if(file_size!=6U || write_calls!=2U || read_calls!=scans || active) return 19;
        dsh_history_discard();
        if(!recall(0U,6U,3U) || !recall(1U,6U,022U) || !recall(2U,6U,1U)) return 20;
        /* Pressure never clears a persistent write block. */
        reset();unknown_write=-1;record(6U,1U);unknown_write=0;
        for(i=0;i<32U;++i) record(180U,2U);
        if(dsh_history_count>16U || dsh_history_cost>512U || write_calls!=1U || active) return 21;
        dsh_history_discard();if(used || dsh_history_persistent!=DSH_HISTORY_BLOCKED) return 22;
        puts("DSH V185 exact record, outcome, prefix, pressure and interleaving: PASS");
        return 0;
}
