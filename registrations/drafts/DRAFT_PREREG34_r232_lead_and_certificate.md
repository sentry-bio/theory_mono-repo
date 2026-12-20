# Draft pre-registration: Marker lead scaling and four-point family certificate on new GTDB R232 bacterial genomes

**Status: DRAFT — NOT REGISTERED.** Do not run on R232 until GTDB R232 is released, the script is hashed, and this file is dated and signed.

## Hypothesis and scope

The reading ceiling says that across independent aligned sites, the signal for a short internal branch against its rivals grows as the square root of sequence length, so a normalized decision lead grows as $\sqrt{m}$ in the number $m$ of marker proteins. The certificate theorem (`lean-reading-ceiling/Certificate.lean`, `Certificate.certificate`, `Certificate.reader_error_delta`) says that when site votes are summed within marker proteins before squaring,

$$z^2 = \frac{\left(\sum_g s_g\right)^2}{2 \sum_g s_g^2},$$

and each marker vote compares the proposed reference and its rival *through a fourth partner* in the proposed family (`Rates.fourPoint_bias`), the probability that a wrong rival clears $z^2 \ge \ln(N/\delta)$ is at most $\delta/N$ under conditional symmetry, without a tuned threshold and without first-order bias from unequal evolutionary rates.

This registration tests both predictions prospectively on bacterial species representatives that are **new in GTDB R232** relative to the R220 reference catalogue (species cluster absent in R220).

## Reference catalogue and queries

- **Reference catalogue:** the frozen R220 bacterial species representatives and their `bac120` marker alignments, unchanged from R220. No R232 genome enters the reference.
- **Queries:** all R232 bacterial species representatives whose species name is absent from R220, with at least 60 of the 120 markers present. If more than 5,000 qualify, draw a deterministic hash-sorted sample of 5,000 before reading any alignment (`sha256` of accession, ascending).
- **Candidate pool:** for each query, the $K = 24$ nearest R220 references by overall amino-acid identity across shared markers (`N` = number of distinct R220 families in the pool minus one).

## Two quantities fixed in advance

1. **Marker-count scaling.** For $m \in \{15, 30, 60, 120\}$, take a seeded deterministic permutation of the 120 markers (fixed before hashing, stratified so ribosomal proteins are spread evenly across quartiles), retain the first $m$ markers (queries with at least $m$ present in that prefix), and compute for each represented-family query the median-over-queries four-point $z = S / \sqrt{2V}$ between the top family and its strongest rival. Fit the ordinary least-squares slope of $\ln(\text{median } z)$ on $\ln m$.
2. **Four-point certificate at nominal risk $\delta = 0.01$.** For each query, let $f_1$ be the R220 family of the nearest reference (by mean identity across shared markers), let $r_1 \in f_1$ be that reference, and let $o \in f_1 \setminus \{r_1\}$ be the second-nearest reference in $f_1$ (if $|f_1| = 1$ in the catalogue, the certificate abstains). For every rival family $f \ne f_1$ in the pool, with nearest member $a \in f$, define the per-marker vote

$$s_g(f) = \sum_{i \in g} \tfrac{1}{2}\Bigl(\mathbf{1}[q_i = r_{1,i}]\mathbf{1}[o_i \ne a_i] + \mathbf{1}[o_i = r_{1,i}]\mathbf{1}[q_i \ne a_i] - \mathbf{1}[q_i = a_i]\mathbf{1}[o_i \ne r_{1,i}] - \mathbf{1}[o_i = a_i]\mathbf{1}[q_i \ne r_{1,i}]\Bigr)$$

over aligned columns $i$ of marker $g$ where all four sequences have a non-gap residue. Certify $f_1$ if and only if for every rival family $f$ in the pool, $S(f) = \sum_g s_g(f) > 0$ and $S(f)^2 / (2 \sum_g s_g(f)^2) \ge \ln(N / 0.01)$. Otherwise abstain.

For comparison on the same queries and candidate pools, also compute the **two-way** marker certificate, with $s_g^{\mathrm{2way}}(f) = \sum_{i \in g}(\mathbf{1}[q_i = r_{1,i}] - \mathbf{1}[q_i = a_i])$ and the same threshold $\ln(N / 0.01)$.

## Verdict rules (all five must pass for `CONFIRMED AS REGISTERED`)

- **L1 (square-root lead scaling).** The fitted slope of $\ln(\text{median } z)$ on $\ln m$ across $m \in \{15, 30, 60, 120\}$ lies in $[0.40, 0.60]$.
- **L2 (monotone resolution).** Certified coverage among represented-family queries increases strictly with $m$ across $15 < 30 < 60 < 120$, while certified error stays $\le 0.015$ at every $m$.
- **C1 (nominal risk on represented families).** At $m = 120$ and $\delta = 0.01$, among queries whose R232 family is present in R220 and for which the four-point certificate issues a call, the fraction of wrong-family calls is at most $0.010$ (or the exact upper $95\%$ Clopper–Pearson bound on the error count is below $0.015$ if fewer than 1,000 queries are certified).
- **C2 (rate-asymmetry immunity against two-way similarity on represented near-ties).** At $\delta = 0.01$, among represented-family near-tie pairs (R232 family present in R220, and top rival family within $0.03$ amino-acid identity of $r_1$), the four-point certificate's false-certificate rate (wrong-family calls divided by all represented near-tie queries, certified or abstaining) is at most $0.02$, and strictly less than half the two-way certificate's rate on the same queries.
- **C3 (non-trivial coverage & missing-family restraint).** At $m = 120$ and $\delta = 0.01$, the four-point certificate certifies at least $0.35$ of queries whose R232 family is present in R220 (with $\ge 2$ R220 representatives), and falsely names an R220 family on at most $0.05$ of queries whose R232 family is absent from R220.

## Known limitation, stated before the test

When a query belongs to a genuinely new family absent from R220, no candidate in the pool is the true family, and an outgroup family can share a real deeper branch with one R220 family against the others. `Certificate.lean` explicitly does not bound that case. Clause **C3** bound-checks the empirical false-naming rate on missing-family queries separately (`<= 5%`; observed `0.9%` on R226), while **C1** and **C2** test the theorem on represented-family queries where its hypothesis applies.

## Calibration provenance (disclosed; not part of R232)

The construction above was developed and checked on 2,999 bacterial genomes new in R226 relative to R220, where it gave: lead slope $0.491$; represented-family certified error $0/699 = 0.00\%$ at $\delta = 0.02$ (coverage $47.1\%$) and $1/1{,}016 = 0.10\%$ at $\delta = 0.10$ (coverage $68.5\%$); represented near-tie false-certificate rate $0.46\%$ versus $6.84\%$ for the two-way certificate; missing-family false-naming rate $14/1{,}515 = 0.92\%$. Because R226 was inspected during development, R226 cannot serve as a registered test; R232 is unseen at the time of writing.
