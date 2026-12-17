module OperabilityRegularityWitness

# Closed-form witnesses on the scalar two-bus constant-power fixture of
# LoadGroundingWitness (source V0 = 1, series impedance z, nominal demand s,
# demand scale λ). No power-flow solver is used: both roots, the nose, the
# Jacobian and the fixed-point certificate threshold are evaluated from closed
# forms.
#
#   Power-flow equation:  V = V0 − z·conj(λs)/conj(V).
#   Roots:   |V|⁴ − (V0² − 2λc)|V|² + λ²|z|²|s|² = 0,  c = Re(z·conj(s)),
#            V = (|V|² + conj(z)·λs)/V0          (V0 real).
#   Nose:    the discriminant vanishes at λ* = V0² / (2(c + |z||s|)).
#   Residual F(V) = (V − V0)/z + conj(λs)/conj(V) (current balance at the load);
#   its real Jacobian has determinant 1/|z|² − λ²|s|²/|V|⁴.
#   Banach certificate on the disc |V − V0| ≤ r: the map is a self-map and a
#   contraction for some r in (0, V0) if and only if 4λ|z||s| < V0², so the
#   certified threshold is λc = V0² / (4|z||s|).

using LinearAlgebra

export fixture, nose_scale, certificate_scale, roots, residual, real_jacobian,
       certificate_holds, evaluate_witness

fixture() = (z = 0.08 + 0.16im, s = 0.90 + 0.25im, v0 = 1.0)

nose_scale(f=fixture()) = f.v0^2 / (2 * (real(f.z * conj(f.s)) + abs(f.z) * abs(f.s)))
certificate_scale(f=fixture()) = f.v0^2 / (4 * abs(f.z) * abs(f.s))

"High- and low-voltage roots at demand scale λ (equal at the nose)."
function roots(λ; f=fixture(), at_nose=false)
    S = λ * f.s
    c = real(f.z * conj(S))
    b = f.v0^2 - 2c
    disc = at_nose ? 0.0 : b^2 - 4 * abs2(f.z) * abs2(S)
    disc >= 0 || return nothing
    m_high = (b + sqrt(disc)) / 2
    m_low = (b - sqrt(disc)) / 2
    v(m2) = (m2 + conj(f.z) * S) / f.v0
    (high = v(m_high), low = v(m_low))
end

residual(V, λ; f=fixture()) = (V - f.v0) / f.z + conj(λ * f.s) / conj(V)

"Real 2×2 Jacobian of the residual in (Re V, Im V), from the Wirtinger derivatives."
function real_jacobian(V, λ; f=fixture())
    A = 1 / f.z                         # ∂F/∂V
    B = -conj(λ * f.s) / conj(V)^2      # ∂F/∂conj(V)
    dr = A + B; di = im * (A - B)
    [real(dr) real(di); imag(dr) imag(di)]
end

closed_form_determinant(V, λ; f=fixture()) = 1 / abs2(f.z) - abs2(λ * f.s) / abs(V)^4

"Banach certificate on the disc of radius V0/2 (the best radius for this bound)."
certificate_holds(λ; f=fixture()) = 4 * λ * abs(f.z) * abs(f.s) < f.v0^2

function evaluate_witness()
    f = fixture()
    λstar = nose_scale(f)
    λc = certificate_scale(f)
    rows = Dict{String,Any}[]
    for λ in (0.5, 1.0, 1.6, 1.7)
        r = roots(λ; f)
        for (branch, V) in (("high", r.high), ("low", r.low))
            J = real_jacobian(V, λ; f)
            push!(rows, Dict{String,Any}(
                "demand_scale" => λ, "branch" => branch,
                "voltage" => Dict("real" => real(V), "imag" => imag(V)),
                "voltage_magnitude" => abs(V),
                "residual_magnitude" => abs(residual(V, λ; f)),
                "jacobian_determinant" => det(J),
                "closed_form_determinant" => closed_form_determinant(V, λ; f),
                "jacobian_rank" => rank(J),
                "smallest_singular_value_pu" => minimum(svdvals(J)),
                "distance_from_source_voltage" => abs(V - f.v0),
                "certificate_holds" => certificate_holds(λ; f),
                "inside_certificate_disc" => abs(V - f.v0) <= f.v0 / 2,
            ))
        end
    end
    nose = roots(λstar; f, at_nose=true).high
    Jn = real_jacobian(nose, λstar; f)
    σn = svdvals(Jn)
    # A change of base rescales the residual (A) and voltage (V) coordinates.
    # With V_base = 230 V and S_base = 10 kVA, Z_base = 5.29 Ω, the SI
    # Jacobian is the per-unit one divided by Z_base: every singular value
    # changes by that factor, while rank and determinant sign do not.
    v_base = 230.0; s_base = 10_000.0; z_base = v_base^2 / s_base
    V1 = roots(1.0; f).high
    J1 = real_jacobian(V1, 1.0; f)
    J1_si = J1 / z_base
    (; fixture=f, nose_scale=λstar, certificate_scale=λc, rows,
       nose_voltage=nose, nose_singular_ratio=σn[end] / σn[1],
       nose_residual=abs(residual(nose, λstar; f)),
       beyond_nose_roots=roots(1.8; f),
       base_change=(v_base=v_base, s_base=s_base, z_base=z_base,
                    smallest_singular_value_pu=minimum(svdvals(J1)),
                    smallest_singular_value_si=minimum(svdvals(J1_si)),
                    determinant_sign_pu=sign(det(J1)), determinant_sign_si=sign(det(J1_si)),
                    rank_pu=rank(J1), rank_si=rank(J1_si)))
end

end
