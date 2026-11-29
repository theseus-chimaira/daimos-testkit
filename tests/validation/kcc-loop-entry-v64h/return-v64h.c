/* A return value remains live across its jump to the shared epilogue.
 * The loop's later increment/test must not delete that definition. */
int f(int x)
{
    int i;
    for(i=1;i+1==2;++i) return 1;
    return x;
}
int main(void) { return f(7)!=1; }
