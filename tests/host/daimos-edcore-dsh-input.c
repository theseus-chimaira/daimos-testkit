#include <stdlib.h>
/* Exercise the actual DSH line loop with a transcript-terminal model.
 * The shell parser, kernel and physical DCS are not part of this test.
 */
#define main dsh_application_main
#include "dsh.c"
#include "dsh_interactive.c"
#undef main

#include <stdio.h>
#include <string.h>

static unsigned char keys[512];
static unsigned int key_count, key_pos;
static char screen[DSH_LINE_MAX_CHARS + 2U];
static unsigned int screen_pos, beeps, output_error;

int
dsys_readchar(int fd)
{
        (void)fd;
        if (key_pos == key_count)
                return -1;
        return keys[key_pos++];
}

int
u_putc(int fd, int ch)
{
        (void)fd;
        if (ch == 007) {
                ++beeps;
                return 0;
        }
        if (ch == 010) {
                if (screen_pos == 0U)
                        ++output_error;
                else
                        --screen_pos;
                return 0;
        }
        if (screen_pos >= sizeof(screen)) {
                ++output_error;
                return -1;
        }
        screen[screen_pos++] = (char)ch;
        return 0;
}

int
u_puts(int fd, const char *s)
{
        while (*s != 0)
                if (u_putc(fd, *s++) != 0)
                        return -1;
        return 0;
}

int
u_crlf(int fd)
{
        (void)fd;
        return 0;
}

int
u_put_s6(int fd, const kword_t *words)
{
        (void)fd;
        (void)words;
        return -1;
}

const kword_t *
dsh_var_view(const struct dsh_state *st, const struct dsh_s6 *name,
    unsigned int *len)
{
        static struct dsh_s6 prompt;
        (void)st;
        if (!dsh_s6_eq_text(name, "PS2"))
                return 0;
        dsh_s6_clear(&prompt);
        (void)dsh_s6_append(&prompt, 'C');
        (void)dsh_s6_append(&prompt, ':');
        (void)dsh_s6_append(&prompt, ' ');
        *len = prompt.len;
        return prompt.words;
}

int dsys_getpid(void) { return 12; }
int dsys_getcwd(kword_t *p, unsigned int n) { (void)p; (void)n; return -1; }

int dsh_fd_status(struct dsh_state *st, int rc) { (void)st; return rc; }

static int
complete_fixture(int mode,
    const struct dsh_s6 *word, struct dsh_s6 *match)
{
        if (dsh_s6_eq_text(word, "AB")) {
                if (mode == 'A') return 1;
                if (mode == 'C') return dsh_s6_copy(match, word) == 0;
        }
        if (mode != 'C' || !dsh_s6_eq_text(word, "ECH"))
                return 0;
        dsh_s6_clear(match);
        return dsh_s6_append(match, 'E') == 0 &&
            dsh_s6_append(match, 'C') == 0 &&
            dsh_s6_append(match, 'H') == 0 &&
            dsh_s6_append(match, 'O') == 0;
}


int
dsh_complete_line(const struct dsh_line *line, struct dsh_s6 *word,
    struct dsh_s6 *match)
{
        unsigned int i, start = line->len;
        while (start && dsh_line_get(line, start - 1U) != ' ')
                --start;
        dsh_s6_clear(word);
        for (i = start; i < line->len; ++i)
                if (dsh_s6_append(word, dsh_line_get(line, i)))
                        return 0;
        return complete_fixture(match ? 'C' : 'A', word, match);
}

static void
reset(void)
{
        key_pos = key_count = screen_pos = beeps = output_error = 0U;
        memset(screen, ' ', sizeof(screen));
}

static void
key(int ch)
{
        keys[key_count++] = (unsigned char)ch;
}

static void
type(const char *text)
{
        while (*text != 0)
                key(*text++);
}

static int
check_line(const char *want, unsigned int cursor, unsigned int want_beeps)
{
        unsigned int i, n;

        n = (unsigned int)strlen(want);
        if (dsh_getline_tty(&dsh_main_state) != 0 ||
            dsh_input_line.len != n || screen_pos != cursor ||
            beeps != want_beeps || output_error != 0U ||
            memcmp(screen, want, n) != 0)
                return 0;
        for (i = 0U; i < n; ++i)
                if (dsh_line_get(&dsh_input_line, i) != want[i])
                        return 0;
        for (; i < sizeof(screen); ++i)
                if (screen[i] != ' ')
                        return 0;
        return 1;
}

int
main(void)
{
        unsigned int i;
        char full[DSH_LINE_MAX_CHARS + 1U];

        reset();
        type("abcdeghijkl");
        for (i = 0U; i < 6U; ++i)
                key(002);
        key('f');
        key(006);
        key(0177);
        key('g');
        key('\r');
        if (!check_line("ABCDEFGHIJKL", 7U, 0U))
                return 1;

        reset();
        type("abc");
        key(002);
        key(002);
        key(002);
        key(002);
        key(010);
        key(006);
        key(006);
        key(006);
        key(006);
        key('\r');
        if (!check_line("ABC", 3U, 0U))
                return 2;

        reset();
        for (i = 0U; i < DSH_LINE_MAX_CHARS; ++i) {
                key('A');
                full[i] = 'A';
        }
        full[i] = 0;
        for (i = 0U; i < DSH_LINE_MAX_CHARS / 2U; ++i)
                key(002);
        key('B');               /* refused: buffer full */
        key(010);
        key('B');
        key('\r');
        full[DSH_LINE_MAX_CHARS / 2U - 1U] = 'B';
        if (!check_line(full, DSH_LINE_MAX_CHARS / 2U, 1U))
                return 3;

        reset();
        type("ech");
        key('\t');
        key('\r');
        if (!check_line("ECHO", 4U, 0U))
                return 4;

        reset();
        key(004);
        if (dsh_getline_tty(&dsh_main_state) != -1)
                return 5;

        reset();
        type("CANCEL");
        key(003);
        if (dsh_getline_tty(&dsh_main_state) != 1 ||
            dsh_input_line.len != 0U)
                return 6;

        reset();
        dsh_put_prompt(&dsh_main_state, 1U);
        type("AB");
        key('\t');
        key('\t');
        key('\r');
        /* The mock CR/LF emits nothing. Both initial and redraw prompts
         * must be PS2; the pending line is echoed again after redraw. */
        if (dsh_getline_tty(&dsh_main_state) != 0 ||
            screen_pos != 10U || memcmp(screen, "C: ABC: AB", 10U) ||
            dsh_input_line.len != 2U || beeps || output_error)
                return 7;
        reset();
        type("ech\033A\t\033u");key('\r');
        if(!check_line("ECH",2U,0U)) return 8;
        reset();
        type("ech\t\033u");key('\r');
        if(!check_line("",0U,0U)) return 9;
        reset();
        type("abc\0330rZu");key('\r');
        if(!check_line("ABC",0U,0U)) return 10;
        puts("EDCORE DSH input: 10/10 PASS (including completion undo)");
        return 0;
}

/* New write/diagnostic paths are not part of this read-only fixture. */
int dsh_assign_var(struct dsh_state *st, const struct dsh_s6 *name, const struct dsh_s6 *value, int exported)
{ (void)st; (void)name; (void)value; (void)exported; abort(); }
