static int f(int n)
{
    int a[n];
    a[n-1]=n+1;
    return a[n-1];
}
static int g(int n)
{
    int a[n+1];
    a[n]=n+2;
    return a[n];
}
int main(void) { return f(3)!=4 || g(5)!=7 || f(7)!=8; }
