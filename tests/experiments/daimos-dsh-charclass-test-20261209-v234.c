/* Native counterpart of the V234 host differential fixture. */
#include "dsh_lex.h"
kword_t __test_exit;
int main(void)
{
        int ch,want,flags;
        for(ch=-1;ch<=127;++ch) {
                want=0;
#ifdef DSH_CLASS_OPERATORS_V234
                switch(ch) {
                case ';': want=DSH_T_SEMI; break;
                case '&': want=DSH_T_BG; break;
                case '!': want=DSH_T_PIPE; break;
                case '<': want=DSH_T_REDIR_IN; break;
                case '>': want=DSH_T_REDIR_OUT; break;
                case '(': want=DSH_T_LPAREN; break;
                case ')': want=DSH_T_RPAREN; break;
                }
#endif
                if((ch>='A' && ch<='Z') || ch=='_') want|=16;
                if(ch>='0' && ch<='9') want|=32;
                flags=dsh_charclass_v234(ch);
                if(flags!=want) return ch+2;
        }
        return 0;
}
