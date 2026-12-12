module CoreZeroSequenceWitness

# Package-independent witness for TR-XFMR-CORE-001 and TR-XFMR-CORE-002.
#
# TR-XFMR-CORE-001: a three-limb core admittance in coil coordinates,
#   Y = y_s I + y_m (J - I), is circulant with sequence admittances
#   y1 = y_s - y_m (positive and negative) and y0 = y_s + 2 y_m. Identical
#   uncoupled per-limb shunts (y_m = 0) force y0 = y1; any other y0 needs
#   y_m = (y0 - y1)/3. A balanced (positive-sequence) excitation draws the
#   same current from both, so a balanced no-load test cannot tell them apart.
#
# TR-XFMR-CORE-002: a star-star unit, 1:1 in per unit, magnetizing branch on
#   the primary coils, primary star unearthed and fed by a stiff balanced
#   source, secondary star solidly earthed, one phase-to-neutral impedance
#   load. Summing the primary coil currents gives V_N = i_a/(3 y0), so the
#   load sees z + 1/(3 y0) in series. With the primary star earthed, V_N = 0
#   and y0 drops out. Each case is solved twice: by the closed form and by a
#   direct linear solve of the coil and terminal equations.
#
# All quantities are per unit on the unit's own base. The fixture values are
# declared illustrations, not typical data for any transformer.

using LinearAlgebra

export witness_fixture, core_matrix, sequence_admittances, solve_closed_form,
       solve_direct, evaluate_witness

const A = cis(2pi/3)

function witness_fixture()
    (; z_leak = 0.01 + 0.04im,          # leakage per leg
       y1 = 0.002 - 0.01im,             # positive-sequence magnetizing admittance
       y0_three_limb = 1 / (0.1 + 1.0im), # declared low-reluctance zero-sequence path
       z_load = 1.0 + 0.0im,            # phase-to-neutral load on phase a
       v_source = [1.0 + 0im, A^2, A])  # balanced positive sequence a, b, c
end

core_matrix(y0, y1) = ((y0 + 2y1)/3) * I(3) + ((y0 - y1)/3) * (ones(3,3) - I(3))

"""Sequence admittances (y0, y1, y2) of a 3x3 coil-coordinate core matrix."""
function sequence_admittances(Y)
    F = [1 1 1; 1 A A^2; 1 A^2 A] / sqrt(3)   # columns: zero, positive, negative
    S = F' * Y * F
    (; y0 = S[1,1], y1 = S[2,2], y2 = S[3,3], off_diagonal = norm(S - Diagonal(diag(S)), Inf))
end

"""Closed form: loaded-phase secondary voltage and primary star voltage."""
function solve_closed_form(f, y0; earthed_primary::Bool)
    zs = earthed_primary ? f.z_leak : f.z_leak + 1 / (3y0)
    u_a = f.v_source[1] / (1 + zs / f.z_load)
    i_a = u_a / f.z_load
    (; u_a, v_star = earthed_primary ? 0.0im : i_a / (3y0))
end

"""
Direct solve of the coil and terminal equations. Unknowns: primary coil
currents j (3), secondary coil currents i (3), secondary terminal voltages u
(3), primary star voltage v_n (1, or fixed at zero when earthed).
"""
function solve_direct(f, Y; earthed_primary::Bool)
    n = earthed_primary ? 9 : 10
    M = zeros(ComplexF64, n, n); r = zeros(ComplexF64, n)
    J(k) = k; Ii(k) = 3 + k; U(k) = 6 + k; VN = 10
    row = 0
    # primary coil current = core current + current transferred to the secondary
    for k in 1:3
        row += 1
        M[row, J(k)] = 1; M[row, Ii(k)] = -1
        for m in 1:3
            # core current Y (v_source - v_n)
            r[row] += Y[k,m] * f.v_source[m]
            earthed_primary || (M[row, VN] += Y[k,m])
        end
    end
    # secondary coil voltage = primary coil voltage - leakage drop (1:1 ratio)
    for k in 1:3
        row += 1
        M[row, U(k)] = 1; M[row, Ii(k)] = f.z_leak
        r[row] = f.v_source[k]
        earthed_primary || (M[row, VN] = 1)
    end
    # secondary loads: phase a impedance to the earthed star, b and c open
    for k in 1:3
        row += 1
        k == 1 ? (M[row, Ii(k)] = 1; M[row, U(k)] = -1 / f.z_load) : (M[row, Ii(k)] = 1)
    end
    # an unearthed primary star carries no net current
    if !earthed_primary
        row += 1
        for k in 1:3; M[row, J(k)] = 1; end
    end
    x = M \ r
    (; u_a = x[U(1)], v_star = earthed_primary ? 0.0im : x[VN],
       residual = norm(M * x - r, Inf))
end

function evaluate_witness()
    f = witness_fixture()
    models = [("per_limb_diagonal", f.y1), ("three_limb_coupled", f.y0_three_limb)]
    rows = Dict{String,Any}[]
    for (name, y0) in models, earthed in (false, true)
        Y = core_matrix(y0, f.y1)
        c = solve_closed_form(f, y0; earthed_primary=earthed)
        d = solve_direct(f, Y; earthed_primary=earthed)
        push!(rows, Dict{String,Any}(
            "core_model" => name, "primary_star" => earthed ? "earthed" : "unearthed",
            "loaded_phase_voltage_pu" => abs(d.u_a),
            "primary_star_voltage_pu" => abs(d.v_star),
            "closed_form_minus_direct_pu" => abs(c.u_a - d.u_a) + abs(c.v_star - d.v_star),
            "direct_residual" => d.residual))
    end
    Ydiag = core_matrix(f.y1, f.y1); Y3 = core_matrix(f.y0_three_limb, f.y1)
    sd = sequence_admittances(Ydiag); s3 = sequence_admittances(Y3)
    balanced = f.v_source
    (; fixture = f, rows,
       sequences = Dict("per_limb_diagonal" => sd, "three_limb_coupled" => s3),
       diagonal_is_diagonal = norm(Ydiag - Diagonal(diag(Ydiag)), Inf),
       balanced_current_difference = norm(Ydiag * balanced - Y3 * balanced, Inf),
       coupled_hermitian_min_eig = minimum(eigvals(Hermitian((Y3 + Y3') / 2))))
end

end
