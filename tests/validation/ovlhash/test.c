/* Independent hashlib reference vectors for the exact DOVL identity.
 * Include SHA padding boundaries and more than one input block.
 * Exercise the production source, not a local SHA implementation. */
#include "ovlhash.h"

unsigned long __test_exit;

struct vector {
    unsigned int length;
    unsigned long identity;
};

static const struct vector vectors[] = {
    { 0U, 0166061041230UL },
    { 1U, 0371721520170UL },
    { 55U, 0440021457713UL },
    { 56U, 0050523772216UL },
    { 63U, 0754400334545UL },
    { 64U, 0235327362224UL },
    { 65U, 0612141464666UL },
    { 127U, 0774712377431UL },
    { 128U, 0535565102557UL },
    { 129U, 0742725727113UL },
    { 257U, 0412703731737UL },
};

int main(void)
{
    struct ovlhash state;
    unsigned int i, j;
    for (i = 0U; i < sizeof(vectors)/sizeof(vectors[0]); ++i) {
        ovlhash_init(&state);
        for (j = 0U; j < vectors[i].length; ++j)
            ovlhash_byte(&state, (j * 37U + 11U) & 255U);
        if (ovlhash_identity(&state) != vectors[i].identity)
            return (int)i + 1;
    }
    return 0;
}
