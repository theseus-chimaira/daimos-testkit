/* Exercise the actual DCS scanner against an isolated PI bus.
 * No host socket timing or guest execution is needed for this regression.
 * The scanner status inputs are the existing simulator's internal ABI.
 */
#include "kx10_defs.h"

extern t_stat dcs_doscan(UNIT *);
extern uint32 dcs_rx_rdy, dcs_tx_enable;
extern int dcs_rx_scan, dcs_tx_scan;

static unsigned int irq;
static unsigned int bad_dev;

void set_interrupt(int dev, int lvl)
{
    if (dev != 0300)
        ++bad_dev;
    if (lvl & 7)
        irq = (unsigned int)lvl & 7U;
}

void clr_interrupt(int dev)
{
    if (dev != 0300)
        ++bad_dev;
    irq = 0;
}

static int check(UNIT *u, unsigned int level, unsigned int active)
{
    if (dcs_doscan(u) != SCPE_OK || bad_dev || irq != level)
        return 0;
    return (u->u3 & active) == 0;
}

int main(void)
{
    UNIT u = {0};

    /* Assign a PIA before any scan hit, as a device probe can do. */
    u.u3 = 4;
    if (!check(&u, 0, 0))
        return 1;
    /* A hit stops the scanner. A second poll must retain the request. */
    u.u3 = 040 | 4;
    dcs_rx_rdy = 1U;
    dcs_rx_scan = 0;
    if (!check(&u, 4, 040))
        return 2;
    if (!check(&u, 4, 040))
        return 3;
    /* PIA disabled, then reassigned without releasing the hit. */
    u.u3 &= ~7U;
    if (!check(&u, 0, 040))
        return 4;
    u.u3 |= 5;
    if (!check(&u, 5, 040))
        return 5;
    /* Isolated scanner input after explicit release, no flag present. */
    dcs_rx_rdy = 0;
    u.u3 = 040 | 4;
    if (dcs_doscan(&u) != SCPE_OK || irq || !(u.u3 & 040))
        return 6;
    /* The independent transmitter scanner has the same hold contract. */
    u.u3 = 04000 | (3U << 6);
    dcs_tx_enable = 1U;
    dcs_tx_scan = 0;
    if (!check(&u, 3, 04000))
        return 7;
    if (!check(&u, 3, 04000))
        return 8;
    return 0;
}
