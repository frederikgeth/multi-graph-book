using LinearAlgebra
using Test

include(joinpath(@__DIR__, "..", "transformations", "OperabilityRegularityWitness.jl"))
using .OperabilityRegularityWitness

@testset "Jacobian regularity and fixed-point certificate on the scalar load fixture" begin
    r = evaluate_witness()
    f = r.fixture
    # the fixture is the CP row of the load-model witness: |V| = 0.8592 at scale 1
    @test round(abs(roots(1.0).high); digits=4) == 0.8592
    # the closed-form nose: the two roots meet and the Jacobian is singular
    @test r.nose_scale ≈ f.v0^2 / (2 * (real(f.z * conj(f.s)) + abs(f.z) * abs(f.s)))
    @test abs2(r.nose_voltage) ≈ r.nose_scale * abs(f.z) * abs(f.s)
    @test r.nose_residual ≤ 1e-12
    @test r.nose_singular_ratio ≤ 1e-12
    @test roots(1.8) === nothing                 # no root past the nose
    for row in r.rows
        # both roots solve the equation and are regular points
        @test row["residual_magnitude"] ≤ 1e-12
        @test row["jacobian_rank"] == 2
        @test row["jacobian_determinant"] ≈ row["closed_form_determinant"] rtol = 1e-12
        @test (row["jacobian_determinant"] > 0) == (row["branch"] == "high")
    end
    # the certificate is sufficient only: it fails at scales that still have roots
    @test r.certificate_scale < r.nose_scale
    @test !certificate_holds(1.6) && roots(1.6) !== nothing
    @test certificate_holds(1.0)
    for row in r.rows
        row["certificate_holds"] || continue
        @test row["inside_certificate_disc"] == (row["branch"] == "high")
    end
    # a change of base rescales singular values but not rank or determinant sign
    b = r.base_change
    @test b.smallest_singular_value_si * b.z_base ≈ b.smallest_singular_value_pu
    @test b.rank_pu == b.rank_si == 2
    @test b.determinant_sign_pu == b.determinant_sign_si
end
