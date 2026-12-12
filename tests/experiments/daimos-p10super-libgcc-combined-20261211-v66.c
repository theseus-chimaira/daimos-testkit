/* Combine the existing regression translation units without changing
 * their arithmetic tests. Each is compiled separately with renamed main. */
extern int convert_v66(void);
extern int add_v66(void);
extern int single_v66(void);
extern int counters_v66(void);
int main(void)
{
        int rc;
        rc=convert_v66(); if(rc) return 100+rc;
        rc=add_v66(); if(rc) return 200+rc;
        rc=single_v66(); if(rc) return 300+rc;
        rc=counters_v66(); if(rc) return 400+rc;
        return 0;
}
