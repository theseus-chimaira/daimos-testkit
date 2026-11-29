int f(unsigned long long n, long long m)
{
    int a[n][m];
    a[0][0]=42;
    return sizeof(a)+a[0][0];
}
int g(int n, int (*p)[n])
{
    return sizeof(*p) + p[1][0];
}
