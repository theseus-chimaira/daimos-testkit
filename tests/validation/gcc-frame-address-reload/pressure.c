typedef unsigned long W;
extern W observe(W *, W);
W test(W seed) {
W a0[2];
W a1[2];
W a2[2];
W a3[2];
a0[0] = seed + 0; a0[1] = seed + 1;
a1[0] = seed + 3; a1[1] = seed + 4;
a2[0] = seed + 6; a2[1] = seed + 7;
a3[0] = seed + 9; a3[1] = seed + 10;
W v0 = observe(a0, seed + 0);
W v1 = observe(a1, seed + 1);
W v2 = observe(a2, seed + 2);
W v3 = observe(a3, seed + 3);
a0[1] = v0 + seed;
a1[1] = v1 + seed;
a2[1] = v2 + seed;
a3[1] = v3 + seed;
v0 = observe(a0, v0);
v1 = observe(a1, v1);
v2 = observe(a2, v2);
v3 = observe(a3, v3);
return v0 + v1 + v2 + v3;
}
