/* What a point of haste rating is worth to each casting spec at level 80, by haste rating.
 *
 * A simple model of one fight against one boss: the usual priority list of the spec, cast without a pause. No
 * cooldowns, trinkets, set bonuses, pets, latency or movement. Cast times, damage and procs are those of the spells of
 * 3.3.5a. A cast takes base / speed and blocks the next one for at least max(1, 1.5 / speed) seconds.
 *   speed = (1 + rating / 3279) x talents x raid x procs
 *
 * Build:  cc -O2 -o haste_model tools/bis/haste_model.c -lm
 * Run:    ./haste_model [raid haste, default 1.0815 = Wrath of Air Totem x Swift Retribution]
 */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PER 3279.0          /* haste rating for 100% */
#define FIGHT 4000000.0     /* seconds for one point of the curve */

static uint64_t seed;
static double rnd(void) {   /* xorshift64*, the same numbers for every point of a curve */
    seed ^= seed >> 12; seed ^= seed << 25; seed ^= seed >> 27;
    return (double)((seed * 2685821657736338717ULL) >> 11) / 9007199254740992.0;
}

typedef struct { double next, every, damage; int left; } Dot;
typedef struct { double rating, raid, sp, crit; } In;

static double now, total, floored;      /* time, damage, and time in casts that haste cannot shorten any more */

static double cast(double base, double shorter, double speed) {
    /* base = cast time, 0 for an instant one; shorter = 0.7 for procs that take 30% off cast and global cooldown */
    double gcd = fmax(1.0, 1.5 * shorter / speed), time = fmax(gcd, base * shorter / speed);
    if (time <= 1.0 + 1e-9) floored += time;
    now += time;
    return time;
}
static int tick(Dot *d) {           /* pays the ticks that are due, returns how many */
    int n = 0;
    while (d->left > 0 && d->next <= now) { total += d->damage; d->next += d->every; d->left--; n++; }
    return n;
}
static void start(Dot *d, int ticks, double every, double damage) { d->left = ticks; d->every = every; d->next = now + every; d->damage = damage; }
/* average damage of a hit, with the bonus of a critical strike */
static double hit(double damage, double crit, double bonus) { return damage * (1 + fmin(crit, 1) * bonus); }

/* Wrath until Lunar Eclipse, Starfire while it lasts and until Solar Eclipse, Wrath while that lasts. */
static double balance(In in) {
    double grace = -1, lunar = -99, solar = -99, base = (1 + in.rating / PER) * in.raid * 1.03;     /* Celestial Focus */
    Dot moon = {0}, swarm = {0};
    while (now < FIGHT) {
        double speed = base * (now < grace ? 1.2 : 1);
        int isLunar = now < lunar + 15, isSolar = now < solar + 15;
        tick(&moon); tick(&swarm);
        if (!moon.left) {
            cast(0, 1, speed);
            total += hit(1.3 * (441 + 0.15 * in.sp), in.crit, 1.09);
            start(&moon, 6, 3, hit(1.6 * (200 + 0.13 * in.sp), in.crit, 1.09));
            if (rnd() < in.crit) grace = now + 3;
        } else if (!swarm.left && !isLunar && !isSolar) {
            cast(0, 1, speed);
            start(&swarm, 7, 2, 1.3 * (215 + 0.2 * in.sp));
        } else if (isLunar || (!isSolar && now < lunar + 30)) {
            double crit = in.crit + (isLunar ? 0.4 : 0);
            cast(3, 1, speed);
            total += hit(1.1 * (1130 + 1.2 * in.sp), crit, 1.09);
            if (rnd() < crit) {
                grace = now + 3;
                if (now >= solar + 30 && now >= lunar + 15) solar = now;
            }
        } else {
            cast(1.5, 1, speed);
            total += hit(1.1 * (592 + 0.671 * in.sp) * (isSolar ? 1.4 : 1), in.crit, 1.09);
            if (rnd() < in.crit) {
                grace = now + 3;
                if (now >= lunar + 30 && now >= solar + 15 && rnd() < 0.6) lunar = now;
            }
        }
    }
    return total;
}

static double affliction(In in) {
    double speed = (1 + in.rating / PER) * in.raid, haunt = -99, tap = 0;
    Dot corruption = {0}, unstable = {0}, agony = {0};
    while (now < FIGHT) {
        tick(&corruption); tick(&unstable); tick(&agony);
        if (now >= haunt + 8) { cast(1.5, 1, speed); haunt = now; total += hit(1.3 * (699 + 0.429 * in.sp), in.crit, 1.09); }
        else if (now >= tap) { cast(0, 1, speed); tap = now + 40; }
        else if (unstable.left <= 0) { cast(1.5, 1, speed); start(&unstable, 5, 3, hit(1.75 * (230 + 0.25 * in.sp), in.crit, 1)); }
        else if (agony.left <= 0) { cast(0, 1, speed); start(&agony, 14, 2, 1.75 * (145 + 0.1 * in.sp)); }
        else { cast(2.5, 1, speed); total += hit(1.35 * (735 + 0.857 * in.sp), in.crit, 1.09); }
        /* Haunt and Shadow Bolt keep Corruption up; with Glyph of Quick Decay haste makes it tick faster */
        if (corruption.left <= 0) start(&corruption, 1, 3 / speed, hit(1.9 * (180 + 0.37 * in.sp), in.crit, 1));
    }
    return total;
}

static double demonology(In in) {
    double speed = (1 + in.rating / PER) * in.raid, tap = 0;
    int molten = 0, ticks;
    Dot corruption = {0}, immolate = {0};
    while (now < FIGHT) {
        for (ticks = tick(&corruption); ticks > 0; ticks--) if (rnd() < 0.12) molten = 3;
        tick(&immolate);
        if (!corruption.left) { cast(0, 1, speed); start(&corruption, 6, 3, hit(1.3 * (180 + 0.2 * in.sp), in.crit, 1)); }
        else if (now >= tap) { cast(0, 1, speed); tap = now + 40; }
        else if (!immolate.left) { cast(1.5, 1, speed); total += hit(1.3 * (460 + 0.2 * in.sp), in.crit, 1.09); start(&immolate, 8, 3, hit(1.3 * (157 + 0.2 * in.sp), in.crit, 1)); }
        else if (molten > 0) { cast(2.5, 0.7, speed); molten--; total += hit(1.4 * (786 + 0.714 * in.sp), in.crit, 1.09); }
        else { cast(2.5, 1, speed); total += hit(1.25 * (735 + 0.857 * in.sp), in.crit, 1.09); }
    }
    return total;
}

static double destruction(In in) {
    double speed = (1 + in.rating / PER) * in.raid, conflagrate = -99, chaos = -99, tap = 0;
    int draft = 0;
    Dot immolate = {0}, agony = {0};
    while (now < FIGHT) {
        double shorter = draft > 0 ? 0.7 : 1;
        tick(&immolate); tick(&agony);
        if (now >= conflagrate + 10) { cast(0, 1, speed); conflagrate = now; draft = 3; total += hit(1.3 * (780 + 1.0 * in.sp), in.crit + 0.25, 1.09); }
        else if (!immolate.left) { cast(1.5, shorter, speed); draft--; total += hit(1.4 * (460 + 0.2 * in.sp), in.crit, 1.09); start(&immolate, 5, 3, 1.4 * (157 + 0.2 * in.sp)); }
        else if (now >= chaos + 12) { cast(2, shorter, speed); draft--; chaos = now; total += hit(1.3 * (1621 + 0.857 * in.sp), in.crit, 1.09); }
        else if (now >= tap) { cast(0, 1, speed); tap = now + 40; }
        else if (!agony.left) { cast(0, 1, speed); start(&agony, 12, 2, 1.1 * (145 + 0.1 * in.sp)); }
        else { cast(2.25, shorter, speed); draft--; total += hit(1.35 * (786 + 0.857 * in.sp), in.crit, 1.09); }
    }
    return total;
}

static double arcane(In in) {       /* four Arcane Blasts, then Arcane Missiles, which are 2.5 seconds with Missile Barrage */
    double speed = (1 + in.rating / PER) * in.raid * 1.06;
    int stack = 0, barrage = 0;
    while (now < FIGHT) {
        if (stack >= 4 && barrage) { cast(2.5, 1, speed); total += 1.6 * hit(5 * (362 + 0.331 * in.sp), in.crit, 1.09); stack = barrage = 0; }
        else { cast(2.5, 1, speed); total += (1 + 0.15 * stack) * hit(1.1 * (1280 + 0.814 * in.sp), in.crit, 1.09); if (stack < 4) stack++; if (rnd() < 0.4) barrage = 1; }
    }
    return total;
}

static double fire(In in) {
    double speed = (1 + in.rating / PER) * in.raid, scorch = -99;
    int streak = 0, hot = 0;
    Dot bomb = {0};
    while (now < FIGHT) {
        double ignite = 1.09 * 1.0 + 2.09 * 0.4;        /* 40% of a critical strike once more, over time */
        if (tick(&bomb) && !bomb.left) total += hit(690 + 0.4 * in.sp, in.crit, ignite);
        if (now >= scorch + 28) { cast(1.5, 1, speed); scorch = now; total += hit(417 + 0.43 * in.sp, in.crit, ignite); streak = rnd() < in.crit ? streak + 1 : 0; }
        else if (hot) { cast(0, 1, speed); hot = 0; total += hit(1370 + 1.3 * in.sp + 4 * (113 + 0.05 * in.sp), in.crit, ignite); }
        else if (!bomb.left) { cast(0, 1, speed); start(&bomb, 4, 3, hit(345 + 0.2 * in.sp, in.crit, 1)); }
        else { cast(2.85, 1, speed); total += hit(1020 + 1.15 * in.sp, in.crit, ignite); streak = rnd() < in.crit ? streak + 1 : 0; }
        if (streak == 2) { hot = 1; streak = 0; }
    }
    return total;
}

static double frost(In in) {
    double speed = (1 + in.rating / PER) * in.raid, deep = -99;
    int fingers = 0, brain = 0;
    while (now < FIGHT) {
        double crit = in.crit + (fingers > 0 ? 0.5 : 0);
        if (fingers > 0 && now >= deep + 30) { cast(0, 1, speed); deep = now; fingers--; total += hit(2505 + 2.14 * in.sp, crit, 1.6); }
        else if (brain) { cast(0, 1, speed); brain = 0; if (fingers > 0) fingers--; total += hit(780 + 1.0 * in.sp, crit, 1.6); }
        else { cast(2.5, 1, speed); if (fingers > 0) fingers--; total += hit(1.05 * (835 + 0.957 * in.sp), crit, 1.6); if (rnd() < 0.15) fingers = 2; if (rnd() < 0.15) brain = 1; }
    }
    return total;
}

static double elemental(In in) {
    double speed = (1 + in.rating / PER) * in.raid, lava = -99, totem = -99;
    Dot flame = {0};
    while (now < FIGHT) {
        tick(&flame);
        if (!flame.left) { cast(0, 1, speed); total += hit(1.1 * (500 + 0.214 * in.sp), in.crit, 1.09); start(&flame, 9, 3 / speed, hit(1.6 * (139 + 0.1 * in.sp), in.crit, 1.09)); }
        else if (now >= lava + 8) { cast(1.5, 1, speed); lava = now; total += hit(1.1 * (1355 + 0.77 * in.sp), 1, 1.33); }
        else if (now >= totem + 60) { now += 1; floored += 1; totem = now; }
        else { cast(2, 1, speed); total += 1.2 * hit(1.08 * (769 + 0.914 * in.sp), in.crit, 1.09); }
    }
    return total;
}

static double shadow(In in) {
    double speed = (1 + in.rating / PER) * in.raid, blast = -99;
    Dot touch = {0}, plague = {0};
    while (now < FIGHT) {
        double form = 1.35;
        tick(&touch); tick(&plague);
        if (!touch.left) { cast(1.5, 1, speed); start(&touch, 5, 3 / speed, form * hit(170 + 0.4 * in.sp, in.crit, 1)); }
        else if (!plague.left) { cast(0, 1, speed); start(&plague, 8, 3 / speed, form * hit(172 + 0.185 * in.sp, in.crit, 1)); }
        else if (now >= blast + 5.5) { cast(1.5, 1, speed); blast = now; total += form * hit(1025 + 0.493 * in.sp, in.crit, 1.09); }
        else { cast(3, 1, speed); total += form * hit(3 * (196 + 0.3 * in.sp), in.crit, 1.09); }
    }
    return total;
}

typedef struct { const char *name; double (*run)(In); double sp, crit, own, proc; } Spec;

static double run(const Spec *s, In in) {
    seed = 88172645463325252ULL; now = total = floored = 0;
    double damage = s->run(in);
    return damage / now;
}

/* What a point is worth between two ratings, as a share of what it would be worth if every cast got shorter. */
static double share(const Spec *s, double raid, double from, double to) {
    In low = { from, raid, s->sp, s->crit }, high = { to, raid, s->sp, s->crit };
    return log(run(s, high) / run(s, low)) / log((1 + to / PER) / (1 + from / PER));
}

int main(int argc, char **argv) {
    double raid = argc > 1 ? atof(argv[1]) : 1.0815;
    const Spec specs[] = {      /* spell power, crit, talents, and the proc behind the first of two limits */
        { "Balance", balance, 3600, 0.50, 1.03, 1.2 }, { "Affliction", affliction, 3900, 0.35, 1, 1 }, { "Demonology", demonology, 3900, 0.40, 1, 1 },
        { "Destruction", destruction, 3600, 0.40, 1, 1 }, { "Arcane", arcane, 3600, 0.45, 1.06, 1 }, { "Fire", fire, 3600, 0.55, 1, 1 },
        { "Frost", frost, 3600, 0.35, 1, 1 }, { "Elemental", elemental, 3600, 0.50, 1, 1 }, { "Shadow", shadow, 3700, 0.45, 1, 1 } };
    printf("Raid haste x %.4f. What a point of haste is worth, and in brackets the time in casts at the 1 second floor.\n", raid);
    for (size_t i = 0; i < sizeof specs / sizeof *specs; i++) {
        const Spec *s = &specs[i];
        double plain = (1.5 / (s->own * raid) - 1) * PER, other = (1.5 / (s->own * raid * s->proc) - 1) * PER;
        double first = fmin(plain, other), second = fmax(plain, other), base = share(s, raid, 0, first);
        In in = { second + 200, raid, s->sp, s->crit };
        printf("%-12s up to %4.0f: 100%%", s->name, first);
        if (second > first + 1) {
            In middle = { (first + second) / 2, raid, s->sp, s->crit };
            double worth = share(s, raid, first, second) / base;
            run(s, middle);
            printf("   up to %4.0f: %3.0f%% (%2.0f%%)", second, worth * 100, floored / now * 100);
        }
        double worth = share(s, raid, second, second + 700) / base;
        run(s, in);
        printf("   above: %3.0f%% (%2.0f%%)\n", worth * 100, floored / now * 100);
    }
    return 0;
}
