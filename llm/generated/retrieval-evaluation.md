# LLM retrieval evaluation

**Generated report:** deterministic evaluation of the committed corpus and question contracts.

**Status:** `pass`<br>
**Corpus:** `multi-graph-book-mgb-2026-08-17-internal-rc`<br>
**Corpus hash:** `d7e8073eeb10d3289d34b859fab8d9726b566c0da9c4b81250a8ef9da37c3ff3`<br>
**Cases:** 126

This report separates ordinary lexical ranking from qualification-aware contract expansion.
The latter is permitted to add mandatory claims and concepts only after the query router identifies
a curated dangerous-shortcut contract. The character n-gram path is a reproducible surface-semantic proxy; neural embeddings are not bundled in this baseline. Graph traversal is diagnostic only and is not enabled by the production service.

## Summary

| Measure | Result | Release gate? |
| --- | ---: | --- |
| Misconception top-1 routing accuracy | 100.0% | yes |
| Open-corpus lexical evidence recall@5 | 27.8% | diagnostic |
| Open-corpus lexical evidence recall@10 | 33.9% | diagnostic |
| Open-corpus complete evidence@10 | 0.8% | diagnostic |
| Evidence-only lexical recall@5 | 35.5% | diagnostic |
| Evidence-only lexical recall@10 | 40.8% | diagnostic |
| Evidence-only complete evidence@10 | 1.6% | diagnostic |
| Contract-expanded mandatory-record recall | 100.0% | yes |
| Complete contract packets | 100.0% | yes |
| Packets with qualification, failure, shorthand, and scope | 100.0% | yes |
| Corpus-release identity agreement | 100.0% | yes |
| Held-out contract-router firing | 22/33 (66.7%) | yes |
| Held-out expected-contract top-1 | 20/33 (60.6%) | diagnostic |
| Held-out hybrid zero-recall@10 cases | 5/33 | diagnostic |

The diagnostic lexical scores are intentionally not release thresholds. A perfect contract score
cannot be reported as a better ranker score: it measures whether an identified high-risk question
received all evidence mandated by the curated contract.

## Held-out paraphrase benchmark

These questions are not used by the contract router during corpus construction. They test ordinary
retrieval and routing generalization against synthetic paraphrases across the three audiences.
These 33 cases are not human-validated evidence. They cover 11 target evidence sets, with multiple phrasings per target;
the question count must not be treated as that many independent observations.

| Method | Recall@5 | Recall@10 | Complete@10 | Complete cases | Zero-recall cases | MRR@20 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `lexical` | 33.0% | 42.7% | 0.0% | 0/33 | 6/33 | 0.194 |
| `char_tfidf` | 34.6% | 43.3% | 0.0% | 0/33 | 7/33 | 0.218 |
| `hybrid` | 36.0% | 46.6% | 0.0% | 0/33 | 5/33 | 0.213 |
| `graph` | 36.6% | 57.5% | 15.2% | 5/33 | 3/33 | 0.246 |

Held-out contract-router firing: **22/33 (66.7%)**; release floor: **66.7%**.
Expected-contract top-1 agreement: **20/33 (60.6%)**; this remains diagnostic because the set is synthetic and clustered.
Target clusters: **11**, with cluster sizes `[3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3]`; percentage differences are therefore not independent observations.
Hybrid versus lexical complete@10: **0/33** versus **0/33**; hybrid zero-recall@10: **5/33**.
Graph versus hybrid complete@10: **5/33** versus **0/33**.

| Held-out case | Audience | Expected route | Observed top-1 | Router fired | Lexical complete@10 | TF-IDF complete@10 | Hybrid complete@10 | Graph complete@10 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `HOLDOUT-GRAPH-STUDENT` | `student` | `one-universal-network-graph` | `one-universal-network-graph` | yes | no | no | no | no |
| `HOLDOUT-GRAPH-SOFTWARE` | `software_engineer` | `one-universal-network-graph` | `none` | no | no | no | no | no |
| `HOLDOUT-GRAPH-POWER` | `power_engineer` | `one-universal-network-graph` | `radial-is-representation-independent` | yes | no | no | no | no |
| `HOLDOUT-YSPLIT-STUDENT` | `student` | `loads-generators-fixed-graph-membership` | `loads-generators-fixed-graph-membership` | yes | no | no | no | no |
| `HOLDOUT-YSPLIT-SOFTWARE` | `software_engineer` | `loads-generators-fixed-graph-membership` | `loads-generators-fixed-graph-membership` | yes | no | no | no | no |
| `HOLDOUT-YSPLIT-POWER` | `power_engineer` | `loads-generators-fixed-graph-membership` | `loads-generators-fixed-graph-membership` | yes | no | no | no | no |
| `HOLDOUT-YBUS-STUDENT` | `student` | `nodal-operator-is-source-network` | `none` | no | no | no | no | yes |
| `HOLDOUT-YBUS-SOFTWARE` | `software_engineer` | `nodal-operator-is-source-network` | `none` | no | no | no | no | no |
| `HOLDOUT-YBUS-POWER` | `power_engineer` | `nodal-operator-is-source-network` | `none` | no | no | no | no | no |
| `HOLDOUT-PARALLEL-STUDENT` | `student` | `parallel-admittance-implies-decision-equivalence` | `none` | no | no | no | no | no |
| `HOLDOUT-PARALLEL-SOFTWARE` | `software_engineer` | `parallel-admittance-implies-decision-equivalence` | `none` | no | no | no | no | no |
| `HOLDOUT-PARALLEL-POWER` | `power_engineer` | `parallel-admittance-implies-decision-equivalence` | `none` | no | no | no | no | no |
| `HOLDOUT-RADIAL-STUDENT` | `student` | `radial-is-representation-independent` | `none` | no | no | no | no | no |
| `HOLDOUT-RADIAL-SOFTWARE` | `software_engineer` | `radial-is-representation-independent` | `radial-is-representation-independent` | yes | no | no | no | no |
| `HOLDOUT-RADIAL-POWER` | `power_engineer` | `radial-is-representation-independent` | `radial-is-representation-independent` | yes | no | no | no | no |
| `HOLDOUT-KRON-STUDENT` | `student` | `kron-reduction-preserves-everything` | `kron-reduction-preserves-everything` | yes | no | no | no | no |
| `HOLDOUT-KRON-SOFTWARE` | `software_engineer` | `kron-reduction-preserves-everything` | `kron-reduction-preserves-everything` | yes | no | no | no | no |
| `HOLDOUT-KRON-POWER` | `power_engineer` | `kron-reduction-preserves-everything` | `kron-reduction-preserves-everything` | yes | no | no | no | no |
| `HOLDOUT-SEQUENCE-STUDENT` | `student` | `transposition-implies-positive-sequence-exactness` | `none` | no | no | no | no | no |
| `HOLDOUT-SEQUENCE-SOFTWARE` | `software_engineer` | `transposition-implies-positive-sequence-exactness` | `none` | no | no | no | no | yes |
| `HOLDOUT-SEQUENCE-POWER` | `power_engineer` | `transposition-implies-positive-sequence-exactness` | `none` | no | no | no | no | yes |
| `HOLDOUT-GROUND-STUDENT` | `student` | `ground-neutral-reference-are-one-node` | `ground-neutral-reference-are-one-node` | yes | no | no | no | no |
| `HOLDOUT-GROUND-SOFTWARE` | `software_engineer` | `ground-neutral-reference-are-one-node` | `ground-neutral-reference-are-one-node` | yes | no | no | no | no |
| `HOLDOUT-GROUND-POWER` | `power_engineer` | `ground-neutral-reference-are-one-node` | `ground-neutral-reference-are-one-node` | yes | no | no | no | yes |
| `HOLDOUT-DECISION-STUDENT` | `student` | `terminal-equivalence-implies-opf-equivalence` | `terminal-equivalence-implies-opf-equivalence` | yes | no | no | no | no |
| `HOLDOUT-COUPLING-STUDENT` | `student` | `mutual-coupling-is-an-ordinary-parallel-network` | `mutual-coupling-is-an-ordinary-parallel-network` | yes | no | no | no | no |
| `HOLDOUT-COUPLING-SOFTWARE` | `software_engineer` | `mutual-coupling-is-an-ordinary-parallel-network` | `mutual-coupling-is-an-ordinary-parallel-network` | yes | no | no | no | no |
| `HOLDOUT-COUPLING-POWER` | `power_engineer` | `mutual-coupling-is-an-ordinary-parallel-network` | `mutual-coupling-is-an-ordinary-parallel-network` | yes | no | no | no | no |
| `HOLDOUT-SELF-LOOP-STUDENT` | `student` | `self-loop-is-a-shunt-or-circuit-loop` | `self-loop-is-a-shunt-or-circuit-loop` | yes | no | no | no | no |
| `HOLDOUT-SELF-LOOP-SOFTWARE` | `software_engineer` | `self-loop-is-a-shunt-or-circuit-loop` | `self-loop-is-a-shunt-or-circuit-loop` | yes | no | no | no | yes |
| `HOLDOUT-SELF-LOOP-POWER` | `power_engineer` | `self-loop-is-a-shunt-or-circuit-loop` | `self-loop-is-a-shunt-or-circuit-loop` | yes | no | no | no | no |
| `HOLDOUT-DECISION-SOFTWARE` | `software_engineer` | `terminal-equivalence-implies-opf-equivalence` | `reference-matrix-match-proves-source-provenance` | yes | no | no | no | no |
| `HOLDOUT-DECISION-POWER` | `power_engineer` | `terminal-equivalence-implies-opf-equivalence` | `terminal-equivalence-implies-opf-equivalence` | yes | no | no | no | no |

## Audience consistency

| Audience | Cases | Route top-1 | Lexical recall@10 | Contract recall |
| --- | ---: | ---: | ---: | ---: |
| `power_engineer` | 42 | 100.0% | 41.4% | 100.0% |
| `software_engineer` | 42 | 100.0% | 39.2% | 100.0% |
| `student` | 42 | 100.0% | 41.7% | 100.0% |

## Case results

| Case | Audience | Route | Evidence-only recall@10 | Contract complete |
| --- | --- | --- | ---: | --- |
| `EVAL-GRAPH-STUDENT` | `student` | `one-universal-network-graph` | 22.2% | yes |
| `EVAL-GRAPH-SOFTWARE` | `software_engineer` | `one-universal-network-graph` | 33.3% | yes |
| `EVAL-GRAPH-POWER` | `power_engineer` | `one-universal-network-graph` | 22.2% | yes |
| `EVAL-YSPLIT-STUDENT` | `student` | `loads-generators-fixed-graph-membership` | 66.7% | yes |
| `EVAL-YSPLIT-SOFTWARE` | `software_engineer` | `loads-generators-fixed-graph-membership` | 66.7% | yes |
| `EVAL-YSPLIT-POWER` | `power_engineer` | `loads-generators-fixed-graph-membership` | 33.3% | yes |
| `EVAL-YBUS-STUDENT` | `student` | `nodal-operator-is-source-network` | 80.0% | yes |
| `EVAL-YBUS-SOFTWARE` | `software_engineer` | `nodal-operator-is-source-network` | 60.0% | yes |
| `EVAL-YBUS-POWER` | `power_engineer` | `nodal-operator-is-source-network` | 40.0% | yes |
| `EVAL-PARALLEL-STUDENT` | `student` | `parallel-admittance-implies-decision-equivalence` | 66.7% | yes |
| `EVAL-PARALLEL-SOFTWARE` | `software_engineer` | `parallel-admittance-implies-decision-equivalence` | 16.7% | yes |
| `EVAL-PARALLEL-POWER` | `power_engineer` | `parallel-admittance-implies-decision-equivalence` | 50.0% | yes |
| `EVAL-RADIAL-STUDENT` | `student` | `radial-is-representation-independent` | 80.0% | yes |
| `EVAL-RADIAL-SOFTWARE` | `software_engineer` | `radial-is-representation-independent` | 60.0% | yes |
| `EVAL-RADIAL-POWER` | `power_engineer` | `radial-is-representation-independent` | 80.0% | yes |
| `EVAL-KRON-STUDENT` | `student` | `kron-reduction-preserves-everything` | 60.0% | yes |
| `EVAL-KRON-SOFTWARE` | `software_engineer` | `kron-reduction-preserves-everything` | 0.0% | yes |
| `EVAL-KRON-POWER` | `power_engineer` | `kron-reduction-preserves-everything` | 40.0% | yes |
| `EVAL-OPTIKRON-STUDENT` | `student` | `scenario-opti-kron-error-generalizes` | 50.0% | yes |
| `EVAL-OPTIKRON-SOFTWARE` | `software_engineer` | `scenario-opti-kron-error-generalizes` | 50.0% | yes |
| `EVAL-OPTIKRON-POWER` | `power_engineer` | `scenario-opti-kron-error-generalizes` | 50.0% | yes |
| `EVAL-SEQUENCE-STUDENT` | `student` | `transposition-implies-positive-sequence-exactness` | 50.0% | yes |
| `EVAL-SEQUENCE-SOFTWARE` | `software_engineer` | `transposition-implies-positive-sequence-exactness` | 50.0% | yes |
| `EVAL-SEQUENCE-POWER` | `power_engineer` | `transposition-implies-positive-sequence-exactness` | 75.0% | yes |
| `EVAL-STATE-EQUIVALENT-STUDENT` | `student` | `base-state-equivalent-is-globally-exact` | 16.7% | yes |
| `EVAL-STATE-EQUIVALENT-SOFTWARE` | `software_engineer` | `base-state-equivalent-is-globally-exact` | 0.0% | yes |
| `EVAL-STATE-EQUIVALENT-POWER` | `power_engineer` | `base-state-equivalent-is-globally-exact` | 50.0% | yes |
| `EVAL-REFERENCE-STUDENT` | `student` | `reference-or-rank-success-proves-nonsingularity` | 0.0% | yes |
| `EVAL-REFERENCE-SOFTWARE` | `software_engineer` | `reference-or-rank-success-proves-nonsingularity` | 0.0% | yes |
| `EVAL-REFERENCE-POWER` | `power_engineer` | `reference-or-rank-success-proves-nonsingularity` | 33.3% | yes |
| `EVAL-GROUND-STUDENT` | `student` | `ground-neutral-reference-are-one-node` | 75.0% | yes |
| `EVAL-GROUND-SOFTWARE` | `software_engineer` | `ground-neutral-reference-are-one-node` | 100.0% | yes |
| `EVAL-GROUND-POWER` | `power_engineer` | `ground-neutral-reference-are-one-node` | 75.0% | yes |
| `EVAL-DECISION-STUDENT` | `student` | `terminal-equivalence-implies-opf-equivalence` | 0.0% | yes |
| `EVAL-DECISION-SOFTWARE` | `software_engineer` | `terminal-equivalence-implies-opf-equivalence` | 0.0% | yes |
| `EVAL-DECISION-POWER` | `power_engineer` | `terminal-equivalence-implies-opf-equivalence` | 60.0% | yes |
| `EVAL-SELF-LOOP-STUDENT` | `student` | `self-loop-is-a-shunt-or-circuit-loop` | 83.3% | yes |
| `EVAL-SELF-LOOP-SOFTWARE` | `software_engineer` | `self-loop-is-a-shunt-or-circuit-loop` | 50.0% | yes |
| `EVAL-SELF-LOOP-POWER` | `power_engineer` | `self-loop-is-a-shunt-or-circuit-loop` | 50.0% | yes |
| `EVAL-COUPLING-STUDENT` | `student` | `mutual-coupling-is-an-ordinary-parallel-network` | 80.0% | yes |
| `EVAL-COUPLING-SOFTWARE` | `software_engineer` | `mutual-coupling-is-an-ordinary-parallel-network` | 60.0% | yes |
| `EVAL-COUPLING-POWER` | `power_engineer` | `mutual-coupling-is-an-ordinary-parallel-network` | 80.0% | yes |
| `EVAL-SOLVER-VALIDITY-STUDENT` | `student` | `solver-termination-implies-validated-solution` | 25.0% | yes |
| `EVAL-SOLVER-VALIDITY-SOFTWARE` | `software_engineer` | `solver-termination-implies-validated-solution` | 0.0% | yes |
| `EVAL-SOLVER-VALIDITY-POWER` | `power_engineer` | `solver-termination-implies-validated-solution` | 25.0% | yes |
| `EVAL-LOAD-BASE-STUDENT` | `student` | `wye-delta-share-nominal-voltage-base` | 40.0% | yes |
| `EVAL-LOAD-BASE-SOFTWARE` | `software_engineer` | `wye-delta-share-nominal-voltage-base` | 40.0% | yes |
| `EVAL-LOAD-BASE-POWER` | `power_engineer` | `wye-delta-share-nominal-voltage-base` | 40.0% | yes |
| `EVAL-TRANSFORMER-TAP-DOMAIN-STUDENT` | `student` | `fixed-tap-snapshot-preserves-adjustable-transformer` | 33.3% | yes |
| `EVAL-TRANSFORMER-TAP-DOMAIN-SOFTWARE` | `software_engineer` | `fixed-tap-snapshot-preserves-adjustable-transformer` | 33.3% | yes |
| `EVAL-TRANSFORMER-TAP-DOMAIN-POWER` | `power_engineer` | `fixed-tap-snapshot-preserves-adjustable-transformer` | 33.3% | yes |
| `EVAL-TRANSFORMER-WINDING-REVERSAL-STUDENT` | `student` | `transformer-end-swap-is-ordinary-edge-reversal` | 16.7% | yes |
| `EVAL-TRANSFORMER-WINDING-REVERSAL-SOFTWARE` | `software_engineer` | `transformer-end-swap-is-ordinary-edge-reversal` | 16.7% | yes |
| `EVAL-TRANSFORMER-WINDING-REVERSAL-POWER` | `power_engineer` | `transformer-end-swap-is-ordinary-edge-reversal` | 16.7% | yes |
| `EVAL-TERMINAL-PERMUTATION-STUDENT` | `student` | `terminal-permutation-is-cosmetic` | 20.0% | yes |
| `EVAL-TERMINAL-PERMUTATION-SOFTWARE` | `software_engineer` | `terminal-permutation-is-cosmetic` | 20.0% | yes |
| `EVAL-TERMINAL-PERMUTATION-POWER` | `power_engineer` | `terminal-permutation-is-cosmetic` | 0.0% | yes |
| `EVAL-FEASIBILITY-WITNESS-STUDENT` | `student` | `complete-feasibility-status-is-enough` | 25.0% | yes |
| `EVAL-FEASIBILITY-WITNESS-SOFTWARE` | `software_engineer` | `complete-feasibility-status-is-enough` | 25.0% | yes |
| `EVAL-FEASIBILITY-WITNESS-POWER` | `power_engineer` | `complete-feasibility-status-is-enough` | 25.0% | yes |
| `EVAL-UNIT-BASE-STUDENT` | `student` | `unit-base-metadata-is-equivalence` | 25.0% | yes |
| `EVAL-UNIT-BASE-SOFTWARE` | `software_engineer` | `unit-base-metadata-is-equivalence` | 50.0% | yes |
| `EVAL-UNIT-BASE-POWER` | `power_engineer` | `unit-base-metadata-is-equivalence` | 50.0% | yes |
| `EVAL-NEURAL-NEGATIVE-STUDENT` | `student` | `generic-neural-retrieval-is-automatically-better` | 50.0% | yes |
| `EVAL-NEURAL-NEGATIVE-SOFTWARE` | `software_engineer` | `generic-neural-retrieval-is-automatically-better` | 50.0% | yes |
| `EVAL-NEURAL-NEGATIVE-POWER` | `power_engineer` | `generic-neural-retrieval-is-automatically-better` | 50.0% | yes |
| `EVAL-ITERATION-PATHOLOGY-STUDENT` | `student` | `iteration-failure-proves-infeasibility` | 33.3% | yes |
| `EVAL-ITERATION-PATHOLOGY-SOFTWARE` | `software_engineer` | `iteration-failure-proves-infeasibility` | 33.3% | yes |
| `EVAL-ITERATION-PATHOLOGY-POWER` | `power_engineer` | `iteration-failure-proves-infeasibility` | 33.3% | yes |
| `EVAL-CARSON-OPEN-STUDENT` | `student` | `reference-matrix-match-proves-source-provenance` | 25.0% | yes |
| `EVAL-CARSON-OPEN-SOFTWARE` | `software_engineer` | `reference-matrix-match-proves-source-provenance` | 25.0% | yes |
| `EVAL-CARSON-OPEN-POWER` | `power_engineer` | `reference-matrix-match-proves-source-provenance` | 25.0% | yes |
| `EVAL-JOINT-OBSERVATIONS-STUDENT` | `student` | `terminal-equivalence-implies-opf-equivalence` | 40.0% | yes |
| `EVAL-JOINT-OBSERVATIONS-SOFTWARE` | `software_engineer` | `terminal-equivalence-implies-opf-equivalence` | 40.0% | yes |
| `EVAL-JOINT-OBSERVATIONS-POWER` | `power_engineer` | `terminal-equivalence-implies-opf-equivalence` | 60.0% | yes |
| `EVAL-PRACTICE-IMPORT-STUDENT` | `student` | `numeric-round-trip-preserves-field-meaning` | 100.0% | yes |
| `EVAL-PRACTICE-IMPORT-SOFTWARE` | `software_engineer` | `numeric-round-trip-preserves-field-meaning` | 66.7% | yes |
| `EVAL-PRACTICE-IMPORT-POWER` | `power_engineer` | `numeric-round-trip-preserves-field-meaning` | 66.7% | yes |
| `EVAL-PRACTICE-UPDATE-STUDENT` | `student` | `source-outage-is-deletion-in-reduced-graph` | 33.3% | yes |
| `EVAL-PRACTICE-UPDATE-SOFTWARE` | `software_engineer` | `source-outage-is-deletion-in-reduced-graph` | 33.3% | yes |
| `EVAL-PRACTICE-UPDATE-POWER` | `power_engineer` | `source-outage-is-deletion-in-reduced-graph` | 33.3% | yes |
| `EVAL-PRACTICE-DUAL-STUDENT` | `student` | `primal-equivalence-preserves-raw-multipliers` | 33.3% | yes |
| `EVAL-PRACTICE-DUAL-SOFTWARE` | `software_engineer` | `primal-equivalence-preserves-raw-multipliers` | 66.7% | yes |
| `EVAL-PRACTICE-DUAL-POWER` | `power_engineer` | `primal-equivalence-preserves-raw-multipliers` | 33.3% | yes |
| `EVAL-ZERO-KCL-STUDENT` | `student` | `power-balance-enforces-kcl-at-zero-voltage` | 33.3% | yes |
| `EVAL-ZERO-KCL-SOFTWARE` | `software_engineer` | `power-balance-enforces-kcl-at-zero-voltage` | 66.7% | yes |
| `EVAL-ZERO-KCL-POWER` | `power_engineer` | `power-balance-enforces-kcl-at-zero-voltage` | 33.3% | yes |
| `EVAL-TRANSFORMER-PORT-STUDENT` | `student` | `ideal-transformer-is-a-large-admittance` | 33.3% | yes |
| `EVAL-TRANSFORMER-PORT-SOFTWARE` | `software_engineer` | `ideal-transformer-is-a-large-admittance` | 33.3% | yes |
| `EVAL-TRANSFORMER-PORT-POWER` | `power_engineer` | `ideal-transformer-is-a-large-admittance` | 33.3% | yes |
| `EVAL-VANISHING-IMPEDANCE-STUDENT` | `student` | `vanishing-impedance-preserves-ideal-current-sharing` | 25.0% | yes |
| `EVAL-VANISHING-IMPEDANCE-SOFTWARE` | `software_engineer` | `vanishing-impedance-preserves-ideal-current-sharing` | 25.0% | yes |
| `EVAL-VANISHING-IMPEDANCE-POWER` | `power_engineer` | `vanishing-impedance-preserves-ideal-current-sharing` | 25.0% | yes |
| `EVAL-DELTA-COIL-STUDENT` | `student` | `delta-coil-currents-are-terminal-currents` | 75.0% | yes |
| `EVAL-DELTA-COIL-SOFTWARE` | `software_engineer` | `delta-coil-currents-are-terminal-currents` | 75.0% | yes |
| `EVAL-DELTA-COIL-POWER` | `power_engineer` | `delta-coil-currents-are-terminal-currents` | 75.0% | yes |
| `EVAL-PARAMETER-REUSE-STUDENT` | `student` | `zero-parameter-means-absent-term` | 25.0% | yes |
| `EVAL-PARAMETER-REUSE-SOFTWARE` | `software_engineer` | `zero-parameter-means-absent-term` | 25.0% | yes |
| `EVAL-PARAMETER-REUSE-POWER` | `power_engineer` | `zero-parameter-means-absent-term` | 25.0% | yes |
| `EVAL-SOLUTION-MULTIPLICITY-STUDENT` | `student` | `apparent-power-limit-implies-current-admissibility` | 42.9% | yes |
| `EVAL-SOLUTION-MULTIPLICITY-SOFTWARE` | `software_engineer` | `apparent-power-limit-implies-current-admissibility` | 28.6% | yes |
| `EVAL-SOLUTION-MULTIPLICITY-POWER` | `power_engineer` | `apparent-power-limit-implies-current-admissibility` | 57.1% | yes |
| `EVAL-LIMIT-CONVEXITY-STUDENT` | `student` | `convex-rating-implies-convex-opf` | 40.0% | yes |
| `EVAL-LIMIT-CONVEXITY-SOFTWARE` | `software_engineer` | `convex-rating-implies-convex-opf` | 20.0% | yes |
| `EVAL-LIMIT-CONVEXITY-POWER` | `power_engineer` | `convex-rating-implies-convex-opf` | 40.0% | yes |
| `EVAL-NEUTRAL-SHUNTS-STUDENT` | `student` | `apparent-power-limit-implies-current-admissibility` | 28.6% | yes |
| `EVAL-NEUTRAL-SHUNTS-SOFTWARE` | `software_engineer` | `apparent-power-limit-implies-current-admissibility` | 42.9% | yes |
| `EVAL-NEUTRAL-SHUNTS-POWER` | `power_engineer` | `apparent-power-limit-implies-current-admissibility` | 28.6% | yes |
| `EVAL-QUOTIENT-STUDENT` | `student` | `nullspace-implies-removable-gauge` | 50.0% | yes |
| `EVAL-QUOTIENT-SOFTWARE` | `software_engineer` | `nullspace-implies-removable-gauge` | 50.0% | yes |
| `EVAL-QUOTIENT-POWER` | `power_engineer` | `nullspace-implies-removable-gauge` | 25.0% | yes |
| `EVAL-VUF-ZERO-STUDENT` | `student` | `vuf-polynomial-pass-defines-zero-ratio` | 33.3% | yes |
| `EVAL-VUF-ZERO-SOFTWARE` | `software_engineer` | `vuf-polynomial-pass-defines-zero-ratio` | 66.7% | yes |
| `EVAL-VUF-ZERO-POWER` | `power_engineer` | `vuf-polynomial-pass-defines-zero-ratio` | 66.7% | yes |
| `EVAL-PF-WEIGHT-STUDENT` | `student` | `weighted-pf-residual-certifies-ratio` | 33.3% | yes |
| `EVAL-PF-WEIGHT-SOFTWARE` | `software_engineer` | `weighted-pf-residual-certifies-ratio` | 33.3% | yes |
| `EVAL-PF-WEIGHT-POWER` | `power_engineer` | `weighted-pf-residual-certifies-ratio` | 33.3% | yes |
| `EVAL-PF-CLIP-STUDENT` | `student` | `constant-pf-capability-is-clipping` | 33.3% | yes |
| `EVAL-PF-CLIP-SOFTWARE` | `software_engineer` | `constant-pf-capability-is-clipping` | 66.7% | yes |
| `EVAL-PF-CLIP-POWER` | `power_engineer` | `constant-pf-capability-is-clipping` | 33.3% | yes |
| `EVAL-REGULARITY-STUDENT` | `student` | `nonsingular-jacobian-identifies-operating-point` | 33.3% | yes |
| `EVAL-REGULARITY-SOFTWARE` | `software_engineer` | `nonsingular-jacobian-identifies-operating-point` | 33.3% | yes |
| `EVAL-REGULARITY-POWER` | `power_engineer` | `nonsingular-jacobian-identifies-operating-point` | 33.3% | yes |
| `EVAL-CERTIFICATE-STUDENT` | `student` | `failed-solvability-certificate-proves-infeasibility` | 33.3% | yes |
| `EVAL-CERTIFICATE-SOFTWARE` | `software_engineer` | `failed-solvability-certificate-proves-infeasibility` | 33.3% | yes |
| `EVAL-CERTIFICATE-POWER` | `power_engineer` | `failed-solvability-certificate-proves-infeasibility` | 0.0% | yes |

## Interpretation and next boundary

This baseline proves deterministic corpus search, high-risk query routing, and complete context-packet
assembly for the current curated cases. It does not prove robust paraphrase coverage outside the test
set, answer-generation faithfulness, citation correctness in generated prose, neural embedding retrieval quality,
or human-calibrated audience translation. Those remain separate roadmap gates.
