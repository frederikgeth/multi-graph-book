using JSON3
using LinearAlgebra

include(joinpath(@__DIR__, "transformations", "CoreZeroSequenceWitness.jl"))
using .CoreZeroSequenceWitness

r = evaluate_witness()
f = r.fixture
cplx(z) = Dict("re" => real(z), "im" => imag(z))
seq(s) = Dict("y0" => cplx(s.y0), "y1" => cplx(s.y1), "y2" => cplx(s.y2), "off_diagonal" => s.off_diagonal)
v(model, star) = only(row["loaded_phase_voltage_pu"] for row in r.rows
                      if row["core_model"] == model && row["primary_star"] == star)
artifact = Dict(
    "witness_id" => "TR-XFMR-CORE-002",
    "claim_id" => "TR-XFMR-CORE-002",
    "related_claim_ids" => ["TR-XFMR-CORE-001"],
    "source_fixture" => "core_zero_sequence_witness_v0.1.0",
    "model" => Dict(
        "unit" => "three-phase star-star, 1:1 in per unit, no delta winding",
        "core" => "coil-coordinate admittance Y = y_s I + y_m (J - I) on the primary coils",
        "per_limb_diagonal" => "y_m = 0, so y0 = y1",
        "three_limb_coupled" => "y_s = (y0 + 2 y1)/3, y_m = (y0 - y1)/3 with a declared y0",
        "source" => "stiff balanced positive-sequence primary voltages",
        "secondary" => "star solidly earthed; one phase-to-neutral impedance load on phase a",
        "solves" => "closed form z + 1/(3 y0) and a direct linear solve of the coil and terminal equations",
        "values" => "declared illustrations, not typical data",
    ),
    "fixture_pu" => Dict("z_leak" => cplx(f.z_leak), "y1" => cplx(f.y1),
        "y0_three_limb" => cplx(f.y0_three_limb), "z_load" => cplx(f.z_load)),
    "sequence_admittances" => Dict(k => seq(s) for (k, s) in r.sequences),
    "balanced_current_difference" => r.balanced_current_difference,
    "rows" => r.rows,
    "checks" => Dict(
        "per_limb_core_has_equal_sequence_admittances" =>
            isapprox(r.sequences["per_limb_diagonal"].y0, r.sequences["per_limb_diagonal"].y1),
        "coupled_core_realizes_declared_y0" =>
            isapprox(r.sequences["three_limb_coupled"].y0, f.y0_three_limb),
        "balanced_excitation_cannot_distinguish_cores" => r.balanced_current_difference < 1e-14,
        "coupled_core_is_passive" => r.coupled_hermitian_min_eig ≥ 0,
        "closed_form_matches_direct_solve" =>
            all(row["closed_form_minus_direct_pu"] < 1e-12 for row in r.rows),
        "unearthed_primary_core_form_decides_load_voltage" =>
            v("per_limb_diagonal", "unearthed") < 0.1 && v("three_limb_coupled", "unearthed") > 0.85,
        "earthed_primary_core_form_drops_out" =>
            isapprox(v("per_limb_diagonal", "earthed"), v("three_limb_coupled", "earthed")),
    ),
    "interpretation" => "Identical uncoupled per-limb magnetizing shunts fix the zero-sequence magnetizing admittance equal to the positive-sequence one. With an unearthed primary star and no delta winding, a phase-to-neutral load sees the zero-sequence magnetizing impedance in series, so the per-limb model collapses the loaded-phase voltage where a coupled core with a larger y0 does not; with the primary star earthed to a stiff source the core form drops out. A balanced no-load excitation draws the same current from both cores.",
)
output = joinpath(@__DIR__, "generated", "core-zero-sequence-witness.json")
open(output, "w") do io
    JSON3.pretty(io, artifact)
    write(io, '\n')
end
println("wrote $output")
for row in r.rows
    println(rpad(row["core_model"], 20), rpad(row["primary_star"], 11),
        " |u_a| = ", round(row["loaded_phase_voltage_pu"]; digits=4),
        "  |V_N| = ", round(row["primary_star_voltage_pu"]; digits=4))
end
