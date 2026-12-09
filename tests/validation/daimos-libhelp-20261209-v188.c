/* Retain the renderer/scanner regression and add ordinary interface headings.
 * Both are human-visible HELP; only anchored headings are machine syntax. */
#define main libhelp_v75_main
#include "daimos-libhelp-20261207-v75.c"
#undef main

int main(void)
{
        int rc = libhelp_v75_main();
        if (rc) return rc;
        used=pos=opens=closes=0U;
        add("%SIXMD 1");
        add("# @?DEMO - COMPLEX SYNTAX");
        add("## OPTIONS");
        add("### --LONG - LONG FLAG");
        add("## OPERANDS");
        add("### [COUNT NUMBER] [FILE]");
        add("## DESCRIPTION");
        add("LONG DESCRIPTION ONLY");
        add("USAGE IS DEMO");
        if (!topic("DEMO",1,0,
            "DEMO - COMPLEX SYNTAX\r\n\r\n"
            "OPTIONS\r\n\r\n--LONG - LONG FLAG\r\n\r\n"
            "OPERANDS\r\n\r\n[COUNT NUMBER] [FILE]\r\n\r\n"
            "USAGE IS DEMO\r\n")) return 10;
        if (!topic("DEMO",0,0,
            "DEMO - COMPLEX SYNTAX\r\n\r\n"
            "OPTIONS\r\n\r\n--LONG - LONG FLAG\r\n\r\n"
            "OPERANDS\r\n\r\n[COUNT NUMBER] [FILE]\r\n\r\n"
            "DESCRIPTION\r\n\r\nLONG DESCRIPTION ONLY\r\nUSAGE IS DEMO\r\n")) return 11;
        return 0;
}
