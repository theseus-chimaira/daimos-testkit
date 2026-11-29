static volatile unsigned long long n = 2;
static volatile long long m = 3;
int main(void)
{
    int a[n][m];
    int (*p)[m] = a;
    a[0][0]=42;
    a[1][2]=19;
    if (sizeof(a)!=24) return 1;
    if (a[0][0]!=42 || p[1][2]!=19) return 2;
    if (p+1-a!=1) return 3;
    return 0;
}
