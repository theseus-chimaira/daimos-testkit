static char (*step(register char (*p)[3]))[3] { return ++p; }
int main(void)
{
    char a[2][3]={{1,2,3},{4,5,6}};
    return step(a)!=a+1;
}
