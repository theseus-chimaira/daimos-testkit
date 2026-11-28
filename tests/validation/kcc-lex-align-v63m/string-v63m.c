/* Exercise decoded runs and in-place promotion in both directions. */
#include <stddef.h>
#define STR(x) #x
#define NARROW "a\0\x1ff"
#define WIDE L"\x123456789\u03a9\U0001f600"
static unsigned char narrow[] = NARROW "\377" "z";
static wchar_t mixed1[] = NARROW WIDE "b";
static wchar_t mixed2[] = WIDE NARROW;
static char macro[] = STR(ab cd);
static volatile int chars[] = {'\0','\a','\b','\f','\n','\r','\t',
    '\v','\'','"','\\','\?','AB','\x1ff',L'\x800000001'};
int main(void)
{
    if (sizeof narrow != 6 || narrow[0]!='a' || narrow[1] ||
        narrow[2]!=0777 || narrow[3]!=0377 || narrow[4]!='z' || narrow[5])
        return 1;
    if (sizeof mixed1 != 8*sizeof(wchar_t) || mixed1[0]!='a' ||
        mixed1[1] || mixed1[2]!=0777 || mixed1[3]!=0x123456789 ||
        mixed1[4]!=0x3a9 || mixed1[5]!=0x1f600 || mixed1[6]!='b' || mixed1[7])
        return 2;
    if (sizeof mixed2 != 7*sizeof(wchar_t) || mixed2[0]!=0x123456789 ||
        mixed2[1]!=0x3a9 || mixed2[2]!=0x1f600 ||
        mixed2[3]!='a' || mixed2[4] || mixed2[5]!=0777 || mixed2[6])
        return 3;
    if (chars[0] || chars[1]!=7 || chars[2]!=8 || chars[3]!=12 ||
        chars[4]!=10 || chars[5]!=13 || chars[6]!=9 || chars[7]!=11 ||
        chars[8]!=39 || chars[9]!=34 || chars[10]!=92 || chars[11]!=63 ||
        chars[12]!=0101102 || chars[13]!=0777 ||
        chars[14] != L'\x800000001')
        return 4;
    if (macro[0]!='a' || macro[1]!='b' || macro[2]!=' ' ||
        macro[3]!='c' || macro[4]!='d' || macro[5]) return 5;
    return 0;
}
