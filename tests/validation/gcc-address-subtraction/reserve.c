/* Native word-address arithmetic, with an independent absolute bound. */
unsigned long lower[6144];
volatile unsigned long observed;
int main(void)
{
        unsigned long floor;
        int reserve;
        floor=(((unsigned long)lower+01777UL)&~01777UL)+900UL;
        floor+=02000UL;
        reserve=(int)(floor-02000UL-(unsigned long)lower);
        observed=(unsigned long)reserve;
        if(reserve<900 || reserve>1923)
                return 1;
        if((unsigned long)lower+(unsigned long)reserve!=floor-02000UL)
                return 2;
        return 0;
}
unsigned long __test_exit;
