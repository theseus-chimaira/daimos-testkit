/* Common escape mappings must agree in preprocessing and C lexing.
 * Numeric escapes, wide literals, and KCC quoting keep their own rules. */
#if '\a' != 7 || '\b' != 8 || '\f' != 12 || '\n' != 10
#error wrong control escapes in preprocessing
#endif
#if '\r' != 13 || '\t' != 9 || '\v' != 11
#error wrong whitespace escapes in preprocessing
#endif
#if '\\' != 92 || '\'' != 39 || '\"' != 34 || '\?' != 63
#error wrong punctuation escapes in preprocessing
#endif
#if '\123' != 83 || '\x1ab' != 427 || '\q' != 113
#error changed numeric or historical unknown preprocessing escape
#endif
static char s[]="\a\b\f\n\r\t\v\\\'\"\?";
static int v[]={7,8,12,10,13,9,11,92,39,34,63};
int main(void)
{
    int i;
    for(i=0;i<11;++i)
        if(s[i]!=v[i]) return 1;
    if(s[11]!=0) return 2;
    if('\a'!=7 || '\b'!=8 || '\f'!=12 || '\n'!=10 ||
       '\r'!=13 || '\t'!=9 || '\v'!=11 ||
       '\\'!=92 || '\''!=39 || '\"'!=34 || '\?'!=63)
        return 3;
    if('\123'!=83 || '\x1ab'!=427 || L'\u20ac'!=8364)
        return 4;
    return 0;
}
