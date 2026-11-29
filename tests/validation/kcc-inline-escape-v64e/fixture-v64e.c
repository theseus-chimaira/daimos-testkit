/* Numeric escapes must retain both C literal and #if semantics. */
#if '\0' != 0 || '\7' != 7 || '\77' != 63 || '\377' != 255
#error octal preprocessing escape
#endif
#if '\x0' != 0 || '\xAb' != 171 || '\x1ff' != 511
#error hexadecimal preprocessing escape
#endif
#if '\x100000000000000000001' != 1
#error preprocessing escape must retain low nine bits
#endif
#if '\1234' != ((83 << 9) | 52)
#error three-digit octal boundary
#endif
static char a[]="\0\7\77\377\1234\xAb\x1ff";
static int b[]=L"\u0024\u20ac\U0001f600\xFFFFFFFFF\U0010ffff";
int main(void)
{
    if(a[0]!=0 || a[1]!=7 || a[2]!=63 || a[3]!=255 ||
       a[4]!=83 || a[5]!=52 || a[6]!=171 || a[7]!=511 || a[8]!=0)
        return 1;
    if(b[0]!=36 || b[1]!=8364 || b[2]!=128512 ||
       b[3]!=-1 || b[4]!=1114111 || b[5]!=0)
        return 2;
    if(L'\xFFFFFFFFF'!=-1 || L'\u20ac'!=8364 ||
       '\1234'!=((83<<9)|52)) return 3;
    return 0;
}
