/* Exact single conversion helpers; zero and fraction-carry paths. */
extern float __floatsisf(int);
extern float __floatunssisf(unsigned int);
static volatile int signed_v64;
static volatile unsigned int unsigned_v64;
static volatile float result_v64;
unsigned long __test_exit;
int main(void)
{
        signed_v64 = 0;
        result_v64 = __floatsisf(signed_v64);
        if (result_v64 != 0.0f) return 1;
        unsigned_v64 = 0;
        result_v64 = __floatunssisf(unsigned_v64);
        if (result_v64 != 0.0f) return 2;
        signed_v64 = -1024;
        if (__floatsisf(signed_v64) != -1024.0f) return 3;
        signed_v64 = 1024;
        if (__floatsisf(signed_v64) != 1024.0f) return 4;
        signed_v64 = (-34359738367L-1L);
        if (__floatsisf(signed_v64) != -34359738368.0f) return 5;
        signed_v64 = 34359738367L;
        if (__floatsisf(signed_v64) != 34359738368.0f) return 6;
        unsigned_v64 = 0777777777777UL;
        if (__floatunssisf(unsigned_v64) != 68719476736.0f) return 7;
        unsigned_v64 = 34359738368UL;
        if (__floatunssisf(unsigned_v64) != 34359738368.0f) return 8;
        signed_v64 = 134217729L;
        if (__floatsisf(signed_v64) != 134217728.0f) return 9;
        unsigned_v64 = 134217731UL;
        if (__floatunssisf(unsigned_v64) != 134217732.0f) return 10;
        return 0;
}
