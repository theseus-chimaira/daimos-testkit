/* Production completion and packed S6REC reader, with filesystem-only
 * stubs. No RUN, WAIT, PIPE or process-related stub is supplied. */
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "dsh.h"
#include "text.h"
#include "sixmd-desc.h"

static kword_t index_data[128];
static unsigned int index_words, pos, opens, closes;
static int active, missing, read_error, output_error, refuse_close;
static char output[256];
static unsigned int output_len;

static void pack(struct dsh_s6 *s, const char *text)
{
        dsh_s6_clear(s);
        while (*text)
                assert(dsh_s6_append(s, *text++) == 0);
}

static int record_eq(kword_t *p, const char *text)
{
        struct dsh_s6 s;
        return dsh_s6_from_counted(&s, p) == 0 && dsh_s6_eq_text(&s, text);
}

static void add_index(const char *text)
{
        struct dsh_s6 s;
        unsigned int i;
        pack(&s, text);
        index_data[index_words++] = ((kword_t)1 << 30U) | s.len;
        for (i = 0U; i < (s.len + 5U) / 6U; ++i)
                index_data[index_words++] = s.words[i];
}

int dsys_stat(kword_t *p, struct vfs_stat *st)
{
        assert(record_eq(p, "/SYSTEM/MANUAL/COMMANDS"));
        st->type = VFS_TYPE_REG;
        return missing ? -1 : 0;
}

int dsys_open(kword_t *p, unsigned int flags)
{
        assert(!active && flags == SYS_O_RDONLY);
        if (missing)
                return -1;
        if (record_eq(p, "/SYSTEM/MANUAL/COMMANDS"))
                active = 3;
        else if (record_eq(p, "/CONFIG") || record_eq(p, "/"))
                active = 4;
        else
                return -1;
        ++opens;
        pos = 0U;
        return active;
}

/* These fixtures allocate only nonstandard FILE slots. */
int dsys_dup2(int fd, int dst) { (void)fd; (void)dst; abort(); }

int dsys_close(int fd)
{
        assert(fd == active && active > 0);
        if (refuse_close) return -1;
        active = 0;
        ++closes;
        return 0;
}

int dsys_getcwd(kword_t *p, unsigned int n)
{
        struct dsh_s6 s;
        pack(&s, "/CONFIG");
        return dsh_s6_pack(&s, p, n);
}

int dsys_read_words(int fd, kword_t *buf, unsigned int n)
{
        unsigned int i;
        assert(fd == 3 && fd == active);
        if (read_error && pos)
                return -1;
        /* Deliberately split every header and payload at word boundaries. */
        if (n > 1U)
                n = 1U;
        for (i = 0U; i < n && pos < index_words; ++i)
                buf[i] = index_data[pos++];
        return (int)i;
}

int dsys_dirread(int fd, struct vfs_dirent *ent)
{
        static const char *names[] = { "ALPHA", "ALPINE", "OTHER", "DIR" };
        struct dsh_s6 s;
        unsigned int i;
        assert(fd == 4 && fd == active);
        if (read_error && pos)
                return -1;
        if (pos == sizeof(names) / sizeof(names[0]))
                return 0;
        pack(&s, names[pos]);
        ent->name.chars = s.len;
        for (i = 0U; i < VFS_NAME_WORDS; ++i)
                ent->name.words[i] = s.words[i];
        ent->type = pos++ == 3U ? VFS_TYPE_DIR : VFS_TYPE_REG;
        return 1;
}

int dsys_writechar(int fd, int ch)
{
        assert(fd == 1 && output_len + 1U < sizeof(output));
        if (output_error)
                return -1;
        output[output_len++] = (char)ch;
        output[output_len] = 0;
        return 0;
}

int dsys_write_words(int fd, kword_t *buf, unsigned int n)
{
        (void)fd;
        (void)buf;
        (void)n;
        assert(0);
        return -1;
}

static void check(int mode, const char *prefix, const char *expected)
{
        struct dsh_s6 word, match, saved;
        int list = mode == 'A' || mode == 'L';
        unsigned int before = opens;
        int rc;
        pack(&word, prefix);
        saved = word;
        output_len = 0U;
        output[0] = 0;
        rc = (mode=='A' || mode=='C') ?
                dsh_complete_command(&word,list?0:&match) :
                dsh_complete_path(SCD_PATH,&word,list?0:&match);
        assert(rc == (expected != 0));
        assert(memcmp(&word, &saved, sizeof(word)) == 0);
        assert(!active && opens == closes && opens - before <= 1U);
        if (expected)
                assert(list ? strcmp(output, expected) == 0 :
                    dsh_s6_eq_text(&match, expected));
}

int main(void)
{
        unsigned int good_words;
        add_index("ECHO");
        add_index("EDIT");
        add_index("ED");
        add_index("EXIT");
        check('C', "ECH", "ECHO");
        check('C', "E", "E");
        check('A', "ED", "EDIT\r\nED\r\n");
        check('C', "ZZ", 0);
        check('P', "/CONFIG/A", "/CONFIG/ALP");
        check('L', "/CONFIG/ALP", "/CONFIG/ALPHA\r\n/CONFIG/ALPINE\r\n");
        check('P', "ALPH", "ALPHA");
        check('P', "/D", "/DIR");
        check('L', "/D", "/DIR/\r\n");
        check('P', "/MISSING/A", 0);
        check('P', "Z", 0);
        check('P', "", "");
        missing = 1;
        check('C', "E", 0);
        check('P', "A", 0);
        missing = 0;
        read_error = 1;
        check('C', "E", 0);
        check('P', "A", 0);
        read_error = 0;
        output_error = 1;
        check('A', "E", 0);
        check('L', "A", 0);
        output_error = 0;
        good_words = index_words;
        index_data[index_words++] = 0; /* Invalid record type. */
        check('C', "E", 0);
        index_words = good_words;
        index_data[index_words++] = ((kword_t)1 << 30U) | 65U;
        while (index_words < good_words + 12U)
                index_data[index_words++] = 0;
        check('C', "E", 0);
        index_words = good_words;
        index_data[index_words++] = ((kword_t)1 << 30U) | 6U;
        check('C', "E", 0); /* Truncated record. */
        /* A refused provider close is not reported as successful
         * completion; retain the descriptor for the shared owner. */
        index_words = good_words;
        {
                struct dsh_s6 word, match;
                pack(&word, "EC"); refuse_close = 1;
                assert(dsh_complete_command(&word,&match) == 0 && active == 3);
                refuse_close = 0;
                assert(dsh_fd_close(3) == 0 && !active && opens == closes);
                pack(&word, "/CONFIG/"); refuse_close = 1;
                assert(dsh_complete_path(SCD_PATH,&word,&match) == 0 && active == 4);
                refuse_close = 0;
                assert(dsh_fd_close(4) == 0 && !active && opens == closes);
        }
        /* All raw SIXBIT suffix characters: the insertion mask must
         * retain exactly the old quote/operator safety policy. */
        {
                struct dsh_s6 word,candidate,match;
                int ch;
                pack(&word,"A");
                for(ch=040;ch<=0137;++ch) {
                        dsh_s6_clear(&candidate);
                        assert(dsh_s6_append(&candidate,'A')==0);
                        assert(dsh_s6_append(&candidate,ch)==0);
                        assert(dsh_candidate(&word,&candidate,&match,0,0,0)==
                            (strchr(" '\"\\$#*?[];!&()<>",ch)==0));
                }
        }
        puts("DSH direct completion: 21 cases, 2 close refusals, exact ownership PASS");
        return 0;
}
