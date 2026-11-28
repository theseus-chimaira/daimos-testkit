/* Quoted identifiers are normalized after escape decoding, not interned
 * using the unexpanded spelling. Both forms denote the same symbol. */
int `QVAL` = 23;
int main(void)
{
    if (`Q\126AL` != 23) return 1;
    return 0;
}
