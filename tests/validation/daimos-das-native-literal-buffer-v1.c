/* Native DAS2 literal lookup must not overwrite live output queue words.
 * Link real DAS2 code to a bounded in-memory word-file monitor fixture. */
#define DAS_NATIVE 1
#define DAS_NATIVE_PHASE2_ONLY 1
#define DAS_NO_MAIN 1
#include "das.c"
extern int puts(const char *);

static das_word_t literal_words_v1[DAS_REPT_PACK_WORDS + 8U];
static unsigned int file_pos_v1;
static unsigned int file_words_v1;

kword_t dsys_seek(int fd, kword_t offset, unsigned int whence)
{
    if (fd != 3 || whence != SYS_SEEK_SET || offset > file_words_v1)
        return (kword_t)-1;
    file_pos_v1 = (unsigned int)offset;
    return offset;
}

int dsys_read_words(int fd, kword_t *words, unsigned int count)
{
    unsigned int i;
    if (fd != 3 || count > file_words_v1 - file_pos_v1)
        return -1;
    for (i = 0U; i < count; ++i)
        words[i] = literal_words_v1[file_pos_v1++];
    return (int)count;
}

int dsys_write_words(int fd, kword_t *words, unsigned int count)
{
    (void)fd;
    (void)words;
    (void)count;
    return -1;
}

int dsys_writechar(int fd, int ch)
{
    (void)fd;
    return ch;
}

#undef exit
extern void exit(int);
int dsys_exit(int status)
{
    exit(status ? status + 10 : 10);
}

static void add_literal_v1(const char *expr)
{
    unsigned int len = (unsigned int)strlen(expr);
    unsigned int count = lit_record_words(len) - 1U;
    literal_words_v1[file_words_v1++] = len;
    pack_text_words(literal_words_v1 + file_words_v1, count, expr, len);
    file_words_v1 += count;
}

int main(void)
{
    static struct asmctx context;
    static FILE file = { 3, 0, 1 };
    char longest[DAS_MAX_LINE];
    unsigned int i;
    unsigned int offset;
    unsigned int wanted;
    const char *expr = "POINT 9,2(4),8";
    for (i = 0U; i < DAS_MAX_LINE - 1U; ++i)
        longest[i] = '1';
    longest[i] = 0;
    add_literal_v1(expr);
    add_literal_v1(longest);
    context.lit_store.spill.file = &file;
    context.lit_store.spill.words = file_words_v1;
    context.lit_store.records = 2U;
    /* Preserve every pending machine word, not just the first word. */
    for (i = 0U; i < DAS_OUTPUT_BUFFER_WORDS; ++i)
        das_native_output_buffer[i] = DAS_W(0200040000000) + i;
    wanted = literal_image_words(expr, (unsigned int)strlen(expr));
    if (!lit_find_text(&context, longest, DAS_MAX_LINE - 1U, &offset) ||
            offset != wanted)
        return 1;
    if (lit_find_text(&context, "NO-SUCH-LITERAL", 15U, &offset))
        return 2;
    if (!lit_find_text(&context, expr, (unsigned int)strlen(expr), &offset) ||
            offset != 0U)
        return 3;
    for (i = 0U; i < DAS_OUTPUT_BUFFER_WORDS; ++i)
        if (das_native_output_buffer[i] != DAS_W(0200040000000) + i)
            return 4;
    puts("PASS: native literal lookup preserves every buffered output word");
    return 0;
}
