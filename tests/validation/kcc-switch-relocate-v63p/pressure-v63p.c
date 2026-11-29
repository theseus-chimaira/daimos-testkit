static int f(int a,int b,int c,int d,int e,int f,int g)
{
    volatile int v=0;
    int i;
    for(i=0;i<3;i++) {
        switch(a+i) {
        case 0: v+=b; break;
        case 1: v+=c; break;
        case 2: v+=d; break;
        case 3: v+=e; break;
        case 4: v+=f; break;
        case 5: v+=g; break;
        case 6: v-=b; break;
        default: v+=10;
        }
    }
    return v+a+b+c+d+e+f+g;
}
int main(void)
{
    if(f(0,1,2,3,4,5,6)!=27) return 1;
    if(f(3,1,2,3,4,5,6)!=39) return 2;
    if(f(6,1,2,3,4,5,6)!=46) return 3;
    return 0;
}
