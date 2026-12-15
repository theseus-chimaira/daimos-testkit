/* Exact local frame helper from the executor, injected by test driver.
 * Checked allocator is the shared native descriptor fixture. */
#define main ordinary_descriptor_test
#include "daimos-dsh-var-word.c"
#undef main
#include "local-helper.h"
static struct dsh_local_frame outer, inner;
static kword_t *args[3];
static struct dsh_s6 key, val;
static int local(unsigned int n)
{
        args[1]=(kword_t *)&key;args[2]=(kword_t *)&val;
        return dsh_local_set(&state,n,args);
}
#define C(x,n) do { if(!(x))return n; } while(0)
int main(void)
{
        unsigned int i;
        kword_t saved, shadow;
        outer.opt_offset=inner.opt_offset=(unsigned int)-1;
        C(ordinary_descriptor_test()==0,1);
        for(i=0;i<64U;++i){fill(&name,i+1U,'A');fill(&value,i,'V');C(!dsh_var_set(&state,&name,&value,1),2);}
        fill(&key,64U,'A');fill(&val,64U,'X');saved=state.vars[63].meta;
        dsh_local_frame=&outer;refuse=1;
        C(local(3)==2 && outer.used==0 && state.vars[63].meta==saved && live==64,3);
        refuse=0;C(!local(3) && outer.used==1 && live==65,4);
        C(test_at(&state,63,&got_name,&got_value)==1 && same(&key,&got_name) && same(&val,&got_value),5);
        C(local(3)==2 && live==65,6);
        C(!dsh_var_unset(&state,&key) && !test_get(&state,&key) && !test_at(&state,63,&got_name,&got_value),7);
        C((state.vars[63].meta & (DSH_VAR_LOCAL|DSH_VAR_HIDDEN|DSH_VAR_EXPORTED))==(DSH_VAR_LOCAL|DSH_VAR_HIDDEN),8);
        fill(&name,1U,'Z');C(dsh_var_set(&state,&name,&val,1)!=0,9);
        shadow=state.vars[63].meta;dsh_local_frame=&inner;
        C(!local(3) && live==66,10);
        refuse=1;dsh_local_restore(&inner);C(state.vars[63].meta==shadow && live==65,11);
        dsh_local_frame=&outer;refuse=0;
        C(!dsh_var_set(&state,&key,&val,1) && (state.vars[63].meta & DSH_VAR_LOCAL) && test_at(&state,63,&got_name,&got_value)==2,12);
        refuse=1;dsh_local_restore(&outer);C(state.vars[63].meta==saved && live==64 && !bad_free,13);
        refuse=0;for(i=0;i<64U;++i){fill(&name,i+1U,'A');C(!dsh_var_unset(&state,&name),14);}
        C(!live,15);
        for(i=0;i<4U;++i){fill(&key,1U,'A'+i);C(!local(2),16);}
        fill(&key,1U,'E');C(local(2)==2 && outer.used==4,17);
        refuse=1;dsh_local_restore(&outer);C(!live && !bad_free,18);
        return 0;
}
