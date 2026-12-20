// Per-marker amino-acid match and shared-filled-column counter for PREREG35.
// Identical semantics to witness_checks_20261216/code/match.c (gap/unknown code = 20),
// using uint16_t accumulators so markers > 255 columns never wrap.
#include <stdint.h>

void count_markers(
    const uint8_t *q,
    const uint8_t *R,
    long n_ref,
    long L,
    const int32_t *bounds,
    int n_genes,
    uint16_t *matches,
    uint16_t *shared
) {
    for (long r = 0; r < n_ref; r++) {
        const uint8_t *x = R + r * L;
        uint16_t *mr = matches + r * n_genes;
        uint16_t *sr = shared + r * n_genes;
        for (int g = 0; g < n_genes; g++) {
            unsigned a = 0, c = 0;
            int start = bounds[g], end = bounds[g + 1];
            for (int j = start; j < end; j++) {
                unsigned f = (q[j] < 20) & (x[j] < 20);
                c += f;
                a += f & (q[j] == x[j]);
            }
            mr[g] = (uint16_t)a;
            sr[g] = (uint16_t)c;
        }
    }
}
