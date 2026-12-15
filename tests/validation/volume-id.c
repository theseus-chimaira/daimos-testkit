#include "volume_id.h"
#include "volume-id-vectors.h"
unsigned long __test_exit;

static int same(const char *a, const char *b)
{
        while (*a && *a == *b) {
                ++a;
                ++b;
        }
        return *a == *b;
}

int main(void)
{
        unsigned long slot, id, decoded;
        unsigned int i, j, k;
        char text[VOLUME_ID_TEXT_SIZE], plain[9];
        static const char digits[] = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
        static const char forbidden[] = "01IO!abc";

        for (i = 0U; i < sizeof(dates) / sizeof(dates[0]); ++i) {
                slot = 123UL;
                if (volume_id_time(dates[i].year, dates[i].month,
                    dates[i].day, dates[i].hour, dates[i].minute, dates[i].second, &slot)
                    != dates[i].status || slot != dates[i].value)
                        return 1;
                if (dates[i].status == 0 &&
                    (volume_id_clock(dates[i].clock, &slot) != 0 ||
                     slot != dates[i].value))
                        return 2;
        }
        for (i = 0U; i < sizeof(vectors) / sizeof(vectors[0]); ++i) {
                if (volume_id_generate(vectors[i].slot, vectors[i].site,
                    &id) != 0 || id != vectors[i].id ||
                    volume_id_generate(vectors[i].slot, vectors[i].site,
                    &decoded) != 0 || decoded != id)
                        return 3;
                if (volume_id_encode(id, text) != 0 ||
                    !same(text, vectors[i].text) ||
                    volume_id_decode(text, &decoded) != 0 || decoded != id)
                        return 4;
                for (j = 0U, k = 0U; j < 9U; ++j)
                        if (j != 4U)
                                plain[k++] = text[j];
                plain[8] = 0;
                if (volume_id_decode(plain, &decoded) != 0 || decoded != id)
                        return 5;
        }
        /* Every single-bit change in the 40-bit transmitted codeword. */
        if (volume_id_encode(0123456701234UL, text) != 0)
                return 6;
        for (j = 0U; j < 9U; ++j) {
                char original;
                if (j == 4U)
                        continue;
                original = text[j];
                for (k = 0U; k < 32U && digits[k] != original; ++k)
                        ;
                if (k == 32U)
                        return 7;
                for (i = 1U; i < 32U; i <<= 1U) {
                        text[j] = digits[k ^ i];
                        if (volume_id_decode(text, &decoded) == 0)
                                return 8;
                }
                text[j] = original;
        }
        for (i = 0U; forbidden[i]; ++i) {
                char original = text[0];
                text[0] = forbidden[i];
                if (volume_id_decode(text, &decoded) == 0)
                        return 9;
                text[0] = original;
        }
        if (volume_id_decode("", &decoded) == 0 ||
            volume_id_decode("2345-678", &decoded) == 0 ||
            volume_id_decode("2345-67899", &decoded) == 0 ||
            volume_id_decode("2222-2222", &decoded) == 0 ||
            volume_id_encode(0UL, text) == 0)
                return 10;
        /* Same input deliberately yields the same ID: policy owns uniqueness. */
        id = 9UL;
        if (volume_id_generate(0UL, 0U, &id) == 0 ||
            volume_id_generate(123UL, 64U, &id) == 0 ||
            volume_id_generate(VOLUME_ID_SLOT_MAX + 1UL, 0U, &id) == 0 ||
            volume_id_generate(123UL, 17U, (unsigned long *)0) == 0 ||
            id != 9UL || volume_id_clock(0UL, &slot) == 0)
                return 11;
        return 0;
}
