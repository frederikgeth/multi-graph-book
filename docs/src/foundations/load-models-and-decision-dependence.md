# [Load models and decision dependence](@id load-models-and-decision-dependence)

**Page status:** constitutive-model reference chapter with scoped numerical
load-model, connection-map, and continuation witnesses plus independent
reproduction; broader nonlinear and network-level certificates remain future
work.

Two networks can have identical buses, edges, terminals, and ratings while
defining different decision problems because their loads obey different
voltage laws. A graph representation does not identify a load model. The
constitutive relation belongs to the factor or asset layer and must be carried
through any preservation claim.

!!! note "Vocabulary bridge"
    *Electrical state* below means the continuous voltages and currents at an
    operating point. Equipment status, operating scenario, state-estimator
    metadata, load-model parameters, and a learned hidden state are separate
    objects even when software stores them in one state container.

## Five common voltage laws

Let ``v=|\Delta U|`` be the magnitude seen by one load connection and let
``v^{\mathrm{nom}}`` be its declared anchor. For active power, the standard
families can be written as

```math
\begin{aligned}
P_{\mathrm{CP}}(v)&=P^{\mathrm{nom}},\\
P_{\mathrm{CI}}(v)&=P^{\mathrm{nom}}\frac{v}{v^{\mathrm{nom}}},\\
P_{\mathrm{CZ}}(v)&=P^{\mathrm{nom}}\left(\frac{v}{v^{\mathrm{nom}}}\right)^2,\\
P_{\mathrm{ZIP}}(v)&=P^{\mathrm{nom}}\left(\alpha_Z\left(\frac{v}{v^{\mathrm{nom}}}\right)^2+\alpha_I\frac{v}{v^{\mathrm{nom}}}+\alpha_P\right),\\
P_{\mathrm{exp}}(v)&=P^{\mathrm{nom}}\left(\frac{v}{v^{\mathrm{nom}}}\right)^{\gamma_P}.
\end{aligned}
```

Reactive power may use its own coefficients or exponent. Constant power does
not need ``v^{\mathrm{nom}}``; the other laws do. ZIP is a convex combination
only when the declared coefficients are nonnegative and sum to one. Integer
exponents ``0,1,2`` make the exponential family coincide with a ZIP special
case, but arbitrary exponents do not.

At ``v=v^{\mathrm{nom}}`` the families agree by construction. Away from that
point they do not. The same topological graph can therefore produce different
currents, losses, voltage margins, active constraints, and optimal decisions.

## Why this belongs in a graph-model book

Consider a fixed two-bus graph with series impedance ``Z`` and a load at the
receiving bus. The power-flow relation is not just the graph incidence; it is

```math
U_s-U_r=ZI,\qquad S_r=U_r I^*,
```

together with a law for ``S_r`` as a function of ``U_r``. Replacing constant
power by constant impedance changes the equation graph and the feasible set
without changing the bus--branch multigraph. A transformation that preserves
only ``Y`` or connectivity has not preserved the decision problem unless it
also preserves the load relation and the observations that depend on it.

This is a useful counterweight to a common simplification: “the network graph
is unchanged, so the OPF is unchanged.” The graph is one layer of the model;
the load factor is another.

### When a load or generator enters the nodal operator

The factor layer and the nodal operator should not be confused. A constant-
impedance load is a one-terminal shunt factor, so a declared formulation may
stamp its admittance into a diagonal nodal block. A ZIP or constant-power load
may instead be represented by a fixed linear part plus a voltage-dependent
compensation current. The same distinction applies to generators: a fixed
Norton or dynamic equivalent may contribute a matrix block, while a PV/PQ
control, current limit, or inverter control law remains an injection or
constraint relation.

OpenDSS provides a useful engineering example. Its normal solution uses a
system nodal matrix together with compensation currents from nonlinear power-
conversion elements; its direct/admittance option solves with load and
generator equivalents included in the matrix. The documentation also notes
that loads may be switched to an admittance representation for fault studies
and that the fault-study matrix has its own source, generator, and load-current
composition [OpenDSSSolutionTechniques, OpenDSSPowerConversionElements,
OpenDSSLoad, OpenDSSFaultStudyEquations](@cite). This is a solver and study
choice, not a claim that the underlying load has become a line edge or that
the source graph has changed.

The same warning applies to a two-terminal factor whose terminals become the
same resolved node. A fixed linear π section can reduce exactly to a constant-
admittance shunt after terminal-map assembly, but that compiled diagonal term
is not a self-loop edge and does not erase the source factor, its controls,
limits, or provenance. See [Multigraphs for expert modelers](@ref
multigraphs-for-modelers) for the derivation and refusal boundary.

The supplied application-directed distribution equivalent illustrates the
same boundary at feeder scale. Its reduction first constructs a nodal
equivalent and then aggregates PVs and loads at an equivalent node, with
phase-shifting and shunt elements added to preserve the selected study
responses. The resulting model is validated for declared power-flow and EMT
observations; it is not presented as the unique graph of the original feeder
[IswaranThakarNekkalapuVittalKhorsand2026](@cite).

For this reason, a nodal matrix should be annotated with at least:

- the source factor inventory and terminal/attachment maps;
- the study mode and active device state;
- which load, generator, shunt, or source components were stamped into the
  matrix;
- which nonlinear or controlled parts remain in injection and constraint maps;
- the operating point or iteration used for any linearization; and
- the observations, limits, decisions, and recovery maps that remain valid.

## Decision consequences

Load-model choice becomes especially visible in three regimes:

1. **voltage regulation and CVR:** constant-power loads do not reduce demand
   when voltage is lowered, while impedance loads do;
2. **hosting capacity and voltage limits:** a voltage-dependent load can
   partially relieve a binding voltage constraint, changing the reported
   capacity; and
3. **weak feeders and collapse:** constant-power demand can create a nose
   point, so a local high-voltage solution may disappear as the load scale
   increases.

The relevant preservation contract must name the load family, its anchor,
phase or connection map, and whether the decision varies load scale,
voltage, or model parameters. A numerical result that changes after a load
model swap is not necessarily a solver error; it may be the intended change in
the physical problem.

## Per-conductor and connection semantics

For a multiconductor load, ``v`` is not automatically a bus-voltage scalar.
The factor must declare whether it uses phase-to-neutral, phase-to-phase,
sequence, or another terminal combination. A delta load and a wye load can
share the same bus terminals while seeing different voltage coordinates. The
load model therefore belongs beside the terminal map, not as an unqualified
attribute of a graph vertex.

Likewise, a three-phase load may be balanced in name but still have
phase-specific ``P_p`` and ``Q_p`` values. A balanced positive-sequence view
preserves it only when the load relation, grounding, limits, controls, and
observations close under the same phase symmetry.

### Nominal voltage belongs to the load coordinate (LOAD-BASE-001)

For a voltage-dependent load, nominal voltage is not merely descriptive
nameplate metadata. It anchors the normalized terminal voltage used by the
constitutive law. For example, a ZIP active-power law contains

```math
P(V)=P_0\left[
\alpha_Z\left(\frac{|V|}{V_{\mathrm{nom}}}\right)^2
+\alpha_I\left(\frac{|V|}{V_{\mathrm{nom}}}\right)
+\alpha_P\right].
```

The voltage ``V`` and anchor ``V_{\mathrm{nom}}`` must use the same terminal
coordinate. A WYE load uses phase-to-neutral voltage. A DELTA load uses
line-to-line voltage. On a nominal three-phase system with phase-to-neutral
base ``V_{\mathrm{pn}}``, the corresponding line-to-line base is
``V_{\mathrm{ll}}=\sqrt{3}V_{\mathrm{pn}}``. Copying the same numeric value
into both load records changes ``|V|/V_{\mathrm{nom}}`` by a factor of
``\sqrt{3}``; it is a different load law, not a harmless label change.

This rule is declaration-relative. A consistent anchor does not prove that
the source voltage, transformer ratios, terminal map, coefficients, units, or
solved operating point are correct. Those remain separate validation
obligations.

### Executable connection-map probe (LOAD-CONNECTION-001)

The generated `connection_maps` witness in
`experiments/generated/load-grounding-witnesses.json` uses ordered terminals
``(a,b,c,n)`` and applies two explicit linear maps to the same balanced bus:

```math
T_Y\mathbf v = (V_a-V_n,V_b-V_n,V_c-V_n),
\qquad
T_\Delta\mathbf v = (V_a-V_b,V_b-V_c,V_c-V_a).
```

The wye observations have unit magnitude, while the delta observations have
magnitude ``\sqrt{3}`` for the recorded positive-sequence voltage. The bus and
graph are unchanged; only the factor's terminal map changes. This is a small
structural witness, not a complete unbalanced load-flow or rating model.

## [Delta coil currents are not terminal currents](@id delta-coil-current-lesson)

**Predict.** Three oriented coils connect ``a\to b``, ``b\to c`` and ``c\to a``.
At terminal phasors ``V=(3,1,-1)`` V, their currents are ``j=(1,2,-1)`` A,
positive from each coil's first endpoint to its second. Are the terminal currents
also ``(1,2,-1)`` A? Would checking total power identify the wrong individual
coil operating points?

Write the ordered signed incidence before any current array:

```math
C=\begin{bmatrix}1&-1&0\\0&1&-1\\-1&0&1\end{bmatrix},\qquad
u=CV,\qquad i=C^{\mathsf T}j.
```

Here ``u`` contains coil voltages and ``i`` contains currents entering the load
from the three terminals. Thus ``u=(2,2,-4)`` V and ``i=(2,1,-3)`` A. A negative
entry is a signed phasor, not a missing terminal. Coil complex powers are
``s_k=u_k\overline{j_k}``; in this real-valued example they are ``(2,4,4)`` W.
Terminal powers are ``(6,1,3)`` W. Their sums agree, although the individual
coordinates describe different observations.

For any fixed **real** signed incidence, the identity follows by rearranging
finite sums:

```math
\sum_t V_t\overline{(C^{\mathsf T}j)_t}
=\sum_k (CV)_k\overline{j_k}.
```

This is the power-dual current action in claim `LOAD-CONNECTION-002`. Do not
replace the transpose by an inverse: this three-coil matrix has rank two. It has
two related consequences:

- ``C\mathbf1=0``: a common-mode terminal-voltage shift changes no coil voltage,
  and the three coil voltages satisfy ``u_{ab}+u_{bc}+u_{ca}=0``.
- ``C^{\mathsf T}\mathbf1=0``: adding the same circulating current to all three
  coils changes no terminal current.

Add 1 A to each coil current. The new currents ``(2,3,0)`` A give coil powers
``(4,6,0)`` W but the same terminal currents and the same 10 W total. If the
three declared constant-power demands were ``(2,4,4)`` W, all three local load
equations now fail. Terminal KCL and aggregate power cannot detect this change.
The circulation is not an alternative valid solution of those fixed load laws;
it is a deliberately corrupted result that the local equations reject.

### Change coordinates without changing the device

A terminal permutation acts on the columns of ``C`` and the entries of ``V``;
coil ordering stays separate. Reversing one coil orientation negates both its
row of ``C`` and its current. Its power then stays unchanged. Reversing only
the voltage row changes the represented state and can reverse that coil's power.
The companion exercises these actions with non-real phasors as well, so an
incorrect conjugation is not hidden by the real-valued worked example.

```sh
python3 experiments/lessons/delta_connection_maps.py --check
python3 experiments/lessons/delta_connection_maps.py
```

The script is a fixed-incidence algebraic witness, not a BMOPF parser. Native
package connection restrictions are tested separately by the local
`audit_solution` candidate: a two-phase-terminal DELTA load has one coil;
a three-phase-terminal DELTA load has three cyclic coils in map order. A
neutral-containing, repeated or incompatible map, or a power array with the
wrong length, remains unassessed rather than having a terminal silently dropped.
These are the package's supported representation boundaries, not a theorem
that every circuit called delta must use that data structure.

### Source and load returns have different declarations

In the candidate's supported native domain, a source uses the bus neutral as
its return even if the source map lists only phases. The source also grounds
that neutral. Its return current and the reported earth reaction are distinct
contributions, and the reaction must be counted only once when multiple sources
share the same grounded terminal. Omitting or double-counting it can violate
KCL at zero voltage while power balance still passes.

A WYE load uses a neutral only if that neutral is present in its **own** map;
otherwise its reference is earth. A two-terminal SINGLE_PHASE load uses exactly
its two listed endpoints, including a phase-to-phase pair. Neither rule can be
replaced by assuming that every load on a bus with a neutral is phase-to-neutral.
The first audit domain uses default ``n``/``N`` roles, with consistent explicit
bus-neutral declarations; custom terminal conventions are still unassessed.

The package companion audits an analytic circuit containing all these supported
connections and compares its coil currents with a native-coordinate solve. It
also applies the circulating-current corruption while keeping terminal KCL and
total power satisfied. The exact local candidate is recorded in
`experiments/integration/linear-audit-candidate.json`; it remains outside the
published integration pin and MCP. See the
[coverage lesson](@ref verification-coverage-lesson) for what remains unchecked
on the running network. The older nominal-base and terminal-permutation PSK
contracts do not, by themselves, certify these new load equations.

**Transfer exercise.** Keep only a single coil ``a\to c`` with terminal voltages
``(3,-1)`` V and coil current 2 A. Predict its incidence matrix, terminal currents,
and absorbed power. Is adding 1 A invisible at the terminals? **Check your
reasoning:** ``C=[1\ -1]``, terminal currents ``(2,-2)`` A, and power 8 W.
Adding 1 A changes both terminal currents; this one-coil current map has no
circulation null mode. Distinguish a voltage reference freedom from an
unobservable circulating current.

## Modelling checklist

Before comparing two graph views or deleting a factor, record:

- the load connection and ordered terminal map;
- the active and reactive voltage law;
- the nominal voltage anchor and units;
- phase-specific coefficients or exponents;
- whether the law changes with state, control, or time;
- the voltage and current quantities used in limits; and
- whether the study seeks feasibility, load delivery, hosting capacity,
  voltage regulation, or a different decision.

The book's existing parallel-line and transformer cases preserve their load
 equations explicitly. This chapter makes the reason general: constitutive
models are part of the representation contract, even when they are invisible
in a simple graph drawing.

## Scoped numerical witness

The generated artifact `experiments/generated/load-grounding-witnesses.json`
solves one fixed two-bus network under three load laws. With the same source,
series impedance, nominal demand, voltage limit ``|U_r|\ge0.87`` and current
limit ``|I|\le1.00``, the recorded high-voltage solutions are:

| Load law | ``\lvert U_r\rvert`` | ``\lvert I\rvert`` | Voltage limit | Current limit |
| --- | ---: | ---: |:---:|:---:|
| CP | 0.8592 | 1.0872 | fail | fail |
| CI | 0.8803 | 0.9341 | pass | pass |
| CZ | 0.8937 | 0.8348 | pass | pass |
| ZIP (active ``(0.4,0.3,0.3)``, reactive ``(0.2,0.3,0.5)``) | 0.8792 | 0.9310 | pass | pass |

This is a decision witness, not a universal ranking of load models. It shows
that a graph-preserving change of constitutive law can change both feasibility
and the active constraint set.

![Operating-point divergence and continuation boundaries for four load laws.](../assets/load-model-divergence.png)

The left panel places the recorded operating points against the same voltage
and current limits. The right panel is the finite continuation probe: CP is
the first family to fail the declared iteration test, while the other three
families remain traceable through scale 3.0. Neither panel is a universal
voltage-collapse or load-model-ranking theorem.

The artifact
`experiments/generated/load-model-independent-reproduction.json` repeats the
same damped fixed-point calculation with a separate standard-library Python
implementation. It reproduces all four recorded rows and their voltage/current
limit decisions. This supports reproducibility of the declared scalar fixture;
it does not establish global solvability, a universal ranking of load laws, or
the adequacy of CP/CI/CZ/ZIP for a particular utility study. The ZIP row uses
nonnegative active and reactive coefficients that each sum to one; the two
coefficient triples are deliberately distinct to expose that reactive demand
need not follow the active-power law.

### Continuation probe (LOAD-CONTINUATION-001)

The same scalar fixture also includes a demand-scale continuation in
`load_continuation`. It tracks the previous high-voltage iterate over scales
``0.2,0.3,\ldots,3.0`` with damping 0.5. The recorded CP branch converges
through scale 1.7 and fails the declared iteration/residual test at scale 1.8;
CI, CZ, and the ZIP branch remain converged through scale 3.0. This is useful
as a warning that a load-model change can move a numerical branch boundary, but
the boundary is solver- and continuation-specific. It is not a global voltage-
collapse theorem, and the artifact does not claim that the first failed iterate
is the exact saddle-node point.

The generated artifact
`experiments/generated/load-continuation-independent-reproduction.json`
repeats the complete sampled path with a separate standard-library Python
implementation. It matches all convergence flags, every converged voltage and
residual row, and the CP failure scale. This independently reproduces the
algorithm-scoped observation; it still does not convert iteration failure into
an infeasibility certificate or a mathematically continued nose curve.

### Regular points and solvability certificates (LOAD-REGULARITY-001, LOAD-CERTIFICATE-001)

The constant-power row of the same fixture has a closed form, so its nose can be
located without an iteration. With source voltage ``V_0``, impedance ``z`` and
demand ``\lambda s``, the load voltage satisfies

```math
V = V_0 - \frac{z\,\overline{\lambda s}}{\overline{V}},\qquad
|V|^4 - \bigl(V_0^2 - 2\lambda\,\mathrm{Re}(z\bar s)\bigr)|V|^2
  + \lambda^2 |z|^2 |s|^2 = 0 .
```

Two roots exist up to the nose
``\lambda^\star = V_0^2 / \bigl(2(\mathrm{Re}(z\bar s) + |z||s|)\bigr)``,
which is 1.7915 for this fixture. It lies inside the interval between the last
converged scale, 1.7, and the first failed one, 1.8, of the continuation probe.
That agreement comes from the closed form; the iteration alone did not
establish it.

Write the current balance at the load as
``F(V) = (V - V_0)/z + \overline{\lambda s}/\overline{V}``. Its Jacobian with
respect to the real and imaginary parts of ``V`` has determinant

```math
\det J = \frac{1}{|z|^2} - \frac{\lambda^2 |s|^2}{|V|^4},
```

which is positive on the high-voltage root, negative on the low-voltage root,
and zero only at the nose, where the two roots meet at
``|V|^2 = \lambda |z||s|``. Away from the nose both roots are regular points.
A nonsingular Jacobian at a solved point therefore says that the point is
locally isolated, not that it is the high-voltage one. In this scalar case the
determinant sign separates the two roots. In a multiconductor network the
sign changes when the row and column coordinates are ordered or oriented
differently, and the fixture establishes nothing about whether it separates
branches there, so the sign alone is not used as branch evidence. The smallest singular value, often used as
a voltage-stability index [Lof1992](@cite), also depends on the base: the SI
Jacobian is the per-unit one divided by the base impedance, so a fixed
threshold on it is a statement about coordinates. The rank and the determinant
sign do not change with the base.

A region argument can identify the branch. The map
``V \mapsto V_0 - z\,\overline{\lambda s}/\overline{V}`` sends the disc
``|V - V_0| \le r`` into itself and contracts on it for some radius
``0 < r < V_0`` exactly when ``4\lambda|z||s| < V_0^2``; the best radius is
``V_0/2``. By the Banach fixed-point theorem the disc then holds exactly one
root. Because the product of the squared root magnitudes is
``\lambda^2|z|^2|s|^2``, the low-voltage root has ``|V|^2 < V_0^2/4`` there and
lies outside the disc, so the certified root is the high-voltage one.
Conditions of this kind for distribution networks are derived by
[Bolognani2016](@cite), and for multiphase wye and delta loads by
[Bernstein2018](@cite).

The certificate is sufficient only. For this fixture it holds below
``\lambda_c = V_0^2/(4|z||s|)``, which is 1.4962, while roots exist up to
1.7915. Between the two, the high-voltage root exists and the certificate does
not certify it. A failed certificate is inconclusive: it establishes neither
infeasibility nor a nose. A passed one establishes a unique root in its region,
under its load and control model, and nothing outside that region.

The generated artifact `experiments/generated/operability-regularity-witness.json`
records both roots at four demand scales, their residuals, Jacobian
determinants against the closed form, the nose, the certificate threshold, and
the singular values in per-unit and SI coordinates. No power-flow solver is
used. The recorded high-voltage magnitude at scale 1 is 0.8592, the
constant-power row of the table above.

The [quotient and observation lesson](@ref quotients-and-observations) closes
the delta terminal-map example with explicit resistive coil laws: an unchanged
terminal current and total power can coexist with a failed coil equation.
