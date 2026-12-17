using JSON3
using LinearAlgebra

include(joinpath(@__DIR__, "transformations", "OperabilityRegularityWitness.jl"))
using .OperabilityRegularityWitness

r = evaluate_witness()
f = r.fixture
b = r.base_change
cx(v) = Dict("real" => real(v), "imag" => imag(v))
artifact = Dict(
    "witness_id" => "LOAD-REGULARITY-001",
    "claim_id" => "LOAD-REGULARITY-001",
    "related_claim_ids" => ["LOAD-CERTIFICATE-001", "LOAD-CONTINUATION-001"],
    "source_fixture" => "operability_regularity_witness_v0.1.0",
    "model" => Dict(
        "network" => "scalar two-bus constant-power fixture of LoadGroundingWitness, in per unit",
        "source_voltage_pu" => f.v0,
        "series_impedance_pu" => cx(f.z),
        "nominal_demand_pu" => cx(f.s),
        "equation" => "V = V0 - z conj(lambda s) / conj(V); residual F(V) = (V - V0)/z + conj(lambda s)/conj(V)",
        "method" => "closed-form roots, nose, real Jacobian and Banach certificate threshold; no power-flow solver",
    ),
    "nose_scale" => r.nose_scale,
    "nose_scale_formula" => "V0^2 / (2 (Re(z conj(s)) + |z||s|))",
    "nose_voltage" => cx(r.nose_voltage),
    "nose_residual_magnitude" => r.nose_residual,
    "nose_singular_ratio" => r.nose_singular_ratio,
    "certificate_scale" => r.certificate_scale,
    "certificate_scale_formula" => "V0^2 / (4 |z||s|), Banach self-map and contraction on |V - V0| <= V0/2",
    "rows" => r.rows,
    "base_change" => Dict(
        "v_base_V" => b.v_base, "s_base_VA" => b.s_base, "z_base_ohm" => b.z_base,
        "smallest_singular_value_pu" => b.smallest_singular_value_pu,
        "smallest_singular_value_si_S" => b.smallest_singular_value_si,
        "rank_pu" => b.rank_pu, "rank_si" => b.rank_si,
        "determinant_sign_pu" => b.determinant_sign_pu, "determinant_sign_si" => b.determinant_sign_si,
    ),
    "checks" => Dict(
        "both_roots_solve_the_equation" =>
            all(row["residual_magnitude"] <= 1e-12 for row in r.rows),
        "both_roots_have_full_rank_jacobian" =>
            all(row["jacobian_rank"] == 2 for row in r.rows),
        "determinant_matches_closed_form" =>
            all(isapprox(row["jacobian_determinant"], row["closed_form_determinant"]; rtol=1e-12) for row in r.rows),
        "determinant_positive_on_high_negative_on_low" =>
            all((row["branch"] == "high") == (row["jacobian_determinant"] > 0) for row in r.rows),
        "jacobian_singular_at_nose" => r.nose_singular_ratio <= 1e-12,
        "no_root_beyond_nose" => r.beyond_nose_roots === nothing && 1.8 > r.nose_scale,
        "certificate_threshold_below_nose" => r.certificate_scale < r.nose_scale,
        "certificate_fails_where_a_root_exists" =>
            any(!row["certificate_holds"] && row["residual_magnitude"] <= 1e-12 for row in r.rows),
        "certified_disc_holds_high_root_only" =>
            all(row["inside_certificate_disc"] == (row["branch"] == "high")
                for row in r.rows if row["certificate_holds"]),
        "base_change_rescales_singular_values_not_rank_or_sign" =>
            isapprox(b.smallest_singular_value_si * b.z_base, b.smallest_singular_value_pu; rtol=1e-12) &&
            b.rank_pu == b.rank_si && b.determinant_sign_pu == b.determinant_sign_si,
    ),
    "interpretation" => "Away from the nose both roots of the scalar constant-power equation are regular points, so a nonsingular Jacobian does not identify the high-voltage root; in this scalar case the determinant sign does. The smallest singular value changes with the choice of base, unlike the rank. The Banach certificate holds only below the demand scale V0^2/(4|z||s|), below the nose, so between the two a root exists that the certificate does not certify; where it holds, its disc contains the high-voltage root and excludes the low one.",
)
output = joinpath(@__DIR__, "generated", "operability-regularity-witness.json")
open(output, "w") do io
    JSON3.pretty(io, artifact)
    write(io, '\n')
end
println("wrote $output")
