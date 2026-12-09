/* Native word-pointer store sequence; no filesystem dependency. */
static unsigned long data[10];
void store_fields(unsigned long *p)
{
        p[0]=1;
        p[1]=0;
        p[7]=124;
}
int main(void)
{
        data[1]=9;
        data[7]=99;
        data[8]=77;
        store_fields(data);
        return data[0]!=1 || data[1]!=0 || data[7]!=124 || data[8]!=77;
}
