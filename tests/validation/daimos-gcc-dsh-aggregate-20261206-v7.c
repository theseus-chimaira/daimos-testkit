/* Native word-aligned aggregate member copy, dynamic destination index. */
struct name { unsigned int len; unsigned long words[11]; };
struct slot { unsigned int used; struct name name; unsigned long ptr, root, nodes; };
struct slot slots[4];
static struct name source;
static volatile unsigned int index_value;
static void __attribute__((noinline)) copy_name(unsigned int i, const struct name *p)
{
        slots[i].name = *p;
}
int main(void)
{
        unsigned int i,j;
        for (i=0;i<4;i++) {
                slots[i].used=0111+i;
                slots[i].ptr=0222+i;
                slots[i].root=0333+i;
                slots[i].nodes=0444+i;
                slots[i].name.len=0100+i;
                for(j=0;j<11;j++) slots[i].name.words[j]=0123456701234UL+i*16+j;
        }
        source.len=3;
        for(j=0;j<11;j++) source.words[j]=0765432107654UL-j;
        index_value=2;
        copy_name(index_value,&source);
        for(i=0;i<4;i++) {
                if(slots[i].used!=0111+i || slots[i].ptr!=0222+i || slots[i].root!=0333+i || slots[i].nodes!=0444+i) return 1;
                if(slots[i].name.len!=(i==2?3:0100+i)) return 2;
                for(j=0;j<11;j++) if(slots[i].name.words[j]!=(i==2?0765432107654UL-j:0123456701234UL+i*16+j)) return 3;
        }
        return 0;
}
