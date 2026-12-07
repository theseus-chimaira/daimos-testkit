/* Compare a compact record through the production counted reader. */
static int
dsh_test_record_eq(const kword_t *record, const char *text)
{
        struct dsh_s6 value;
        return dsh_s6_from_counted(&value, record) == 0 &&
            dsh_s6_eq_text(&value, text);
}
