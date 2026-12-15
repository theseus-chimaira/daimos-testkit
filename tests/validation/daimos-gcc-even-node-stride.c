/* Six-word structure indexing. No shell, heap or library dependencies. */
struct node { unsigned int words[6]; };
static struct node nodes[4];
static volatile unsigned int index_value=2U;
void set_node(struct node *p,unsigned int i,unsigned int value)
{
        p[i].words[2]=value;
}
int main(void)
{
        set_node(nodes,index_value,012345U);
        if(nodes[2].words[2]!=012345U) return 1;
        if(nodes[0].words[2] || nodes[1].words[2] || nodes[3].words[2]) return 2;
        return 0;
}
