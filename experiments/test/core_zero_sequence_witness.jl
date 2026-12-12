using LinearAlgebra
using Test

include(joinpath(@__DIR__, "..", "transformations", "CoreZeroSequenceWitness.jl"))
using .CoreZeroSequenceWitness

@testset "Per-limb versus three-limb core zero sequence" begin
    r = evaluate_witness()
    f = r.fixture
    sd = r.sequences["per_limb_diagonal"]; s3 = r.sequences["three_limb_coupled"]
    # TR-XFMR-CORE-001: uncoupled identical limbs give y0 = y1 = y2
    @test r.diagonal_is_diagonal == 0
    @test sd.y0 ≈ sd.y1 ≈ sd.y2 ≈ f.y1
    # the coupled matrix realizes the declared y0 with the same y1 and y2
    @test s3.y0 ≈ f.y0_three_limb
    @test s3.y1 ≈ f.y1 && s3.y2 ≈ f.y1
    @test sd.off_diagonal < 1e-14 && s3.off_diagonal < 1e-12
    # a balanced excitation cannot distinguish the two cores
    @test r.balanced_current_difference < 1e-14
    # the coupled core is passive for passive sequence admittances
    @test r.coupled_hermitian_min_eig ≥ 0
    # TR-XFMR-CORE-002: closed form and direct solve agree in every case
    @test all(row["closed_form_minus_direct_pu"] < 1e-12 for row in r.rows)
    @test all(row["direct_residual"] < 1e-12 for row in r.rows)
    v(model, star) = only(row["loaded_phase_voltage_pu"] for row in r.rows
                          if row["core_model"] == model && row["primary_star"] == star)
    # unearthed primary star: the core form decides the load voltage
    @test v("per_limb_diagonal", "unearthed") < 0.1
    @test v("three_limb_coupled", "unearthed") > 0.85
    # earthed primary star: the core form drops out
    @test v("per_limb_diagonal", "earthed") ≈ v("three_limb_coupled", "earthed")
end
