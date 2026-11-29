/* Cases inside nested statements, shared labels, default, break/continue
** and fallthrough, with independent inner dispatch. */
static int nested(int x, int y)
{
    int r=0, i;
    for (i=0;i<3;++i) {
        switch(x) {
        case 0:
            switch(y) {
            case 0: r+=1; break;
            case 1: r+=2; break;
            default: r+=3; break;
            }
            break;
        case 1:
        case 2:
            r+=4;
            continue;
        case 3:
            if (y) {
            case 4: r+=8; break;
            }
            r+=16;
            break;
        case 5: goto done;
        default: r+=32;
        }
        r+=64;
    }
done:
    return r;
}
int main(void)
{
    if(nested(0,0)!=195 || nested(0,1)!=198 || nested(0,7)!=201)
        return 1;
    if(nested(1,0)!=12 || nested(2,7)!=12) return 2;
    if(nested(3,0)!=240 || nested(3,1)!=216 || nested(4,0)!=216)
        return 3;
    if(nested(5,0)!=0 || nested(6,0)!=288) return 4;
    return 0;
}
