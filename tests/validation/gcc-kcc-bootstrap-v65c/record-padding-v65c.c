struct keyword {
    const char *name;
    unsigned char token;
    unsigned short flags;
};
static const struct keyword table[] = {
    {"static", 132, 0},
    {"return", 134, 0},
    {"int", 99, 64}
};
static volatile unsigned int i=1;
int main(void)
{
    if (sizeof(table)!=24) return 1;
    if (table[i].token!=134) return 2;
    if (table[i].name[0]!='r') return 3;
    if (table[i+1].flags!=64) return 4;
    return 0;
}
