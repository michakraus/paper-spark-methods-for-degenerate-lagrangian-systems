# Convergence orders and invariant defects of the SPARK and projective SPARK methods on the 4d
# guiding-centre problem of GeometricProblems.
#
# For every method of the families on the weave pages, at the time steps `STEPS`:
#
#   - the global error |q(T) - q_ref(T)| at T = `T_ORDER`, against Gauss(8) at h = 1e-3,
#     and its order log₂(e(h) / e(h/2)),
#   - the maximum relative error of the energy H and of the toroidal momentum Pζ over [0, T_ORDER],
#   - the constraint residual max |p_n - ϑ(q_n)| over [0, T_ORDER],
#   - the maximum relative change of the first and the second Poincaré invariant over
#     [0, T_PI], with the loop and surface counts of the module, at the first two time steps.
#
# Usage, from the repository root:
#
#     julia --threads=auto --project scripts/guiding-center-4d-orders.jl [--results-dir results]
#
# Writes `guiding-center-4d-orders.csv` into the results directory and prints a Markdown table.

include(joinpath(@__DIR__, "..", "src", "guiding-center-4d.jl"))

module GuidingCenter4dOrders

using ..GuidingCenter4dSPARK
using ..GuidingCenter4dSPARK: integrate_partial, pi_ensemble, quiet_solver_warnings!,
                              tableaus_spark_glvprk, tableaus_spark_glrk,
                              tableaus_spark_lobatto,
                              tableaus_vspark_internal_projection,
                              tableaus_vspark_modified_internal_projection,
                              tableaus_vspark_lobatto_IIIAIIIB_projection,
                              tableaus_vspark_lobatto_IIIBIIIA_projection,
                              tableaus_vspark_modified_lobatto_IIIAIIIB_projection,
                              tableaus_vspark_modified_lobatto_IIIBIIIA_projection,
                              tableaus_vspark_midpoint_projection,
                              tableaus_vspark_modified_midpoint_projection,
                              tableaus_vspark_symmetric_projection, PI_SPEC, NSURFACE
using GeometricIntegrators
using GeometricProblems.GuidingCenter4d
using PoincareInvariants: compute!
using Printf

const STEPS = (0.1, 0.05, 0.025)
const T_ORDER = 10.0
const T_PI = 10.0

# (family, method list, projective): a projective method solves the full force f of
# `idaeproblem`, a SPARK method the gradient force f̄ of `idaeproblem_spark`.
const FAMILIES = (
    ("glvprk", tableaus_spark_glvprk, false),
    ("glrk", tableaus_spark_glrk, false),
    ("lobspark", tableaus_spark_lobatto, false),
    ("pinternal", tableaus_vspark_internal_projection, true),
    ("pinternal", tableaus_vspark_modified_internal_projection, true),
    ("plobatto1", tableaus_vspark_lobatto_IIIAIIIB_projection, true),
    ("plobatto1", tableaus_vspark_lobatto_IIIBIIIA_projection, true),
    ("plobatto2", tableaus_vspark_modified_lobatto_IIIAIIIB_projection, true),
    ("plobatto2", tableaus_vspark_modified_lobatto_IIIBIIIA_projection, true),
    ("pmidpoint", tableaus_vspark_midpoint_projection, true),
    ("pmidpoint", tableaus_vspark_modified_midpoint_projection, true),
    ("psymmetric", tableaus_vspark_symmetric_projection, true)
)

function problem(projective, h, T)
    (projective ? idaeproblem : idaeproblem_spark)(timestep = h, timespan = (0.0, T))
end

function reference()
    sol = integrate(odeproblem(timestep = 1e-3, timespan = (0.0, T_ORDER)), Gauss(8))
    collect(sol.q[end])
end

relmax(x) = maximum(abs, (x .- x[begin]) ./ x[begin])

function diagnostics(projective, method, h, qref)
    prob = problem(projective, h, T_ORDER)
    sol, last_good, _ = integrate_partial(prob, method)
    last_good == ntime(sol) ||
        return (error = NaN, energy = NaN, momentum = NaN, constraint = NaN)

    params = parameters(prob)
    qs = [collect(sol.q[n]) for n in 0:last_good]
    ps = [collect(sol.p[n]) for n in 0:last_good]
    H = [GuidingCenter4d.hamiltonian(0.0, q, params) for q in qs]
    P = [GuidingCenter4d.toroidal_momentum(0.0, q, params) for q in qs]
    C = maximum(maximum(abs, p .- GuidingCenter4d.ϑ(0.0, q, params))
    for (q, p) in zip(qs, ps))

    (error = maximum(abs, qs[end] .- qref),
        energy = relmax(H), momentum = relmax(P), constraint = C)
end

# As `invariant_error` of `src/common.jl`, with the members integrated on all threads. A failed
# member makes the defect NaN rather than truncating the interval, so that every defect in the
# table is taken over the same interval.
function pi_defect(projective, method, h, pinv, init)
    prob = problem(projective, h, T_PI)
    ensemble = collect(pi_ensemble(prob, pinv, init))
    trajectories = Vector{Vector{Vector{Float64}}}(undef, length(ensemble))
    complete = fill(false, length(ensemble))

    Threads.@threads for i in eachindex(ensemble)
        sol, last_good, _ = integrate_partial(ensemble[i], method)
        complete[i] = last_good == ntime(sol)
        trajectories[i] = [collect(sol.q[n]) for n in 0:last_good]
    end

    all(complete) || return NaN
    ts = collect(range(0.0; step = h, length = length(trajectories[begin])))
    relmax(compute!(pinv, trajectories, ts, parameters(prob)))
end

order(e) = [log2(e[i] / e[i + 1]) for i in 1:(length(e) - 1)]

function main(results_dir)
    quiet_solver_warnings!()
    qref = reference()
    pi1 = PI_SPEC.first(PI_SPEC.nloop)
    pi2 = PI_SPEC.second(get(PI_SPEC, :nsurface, NSURFACE))

    rows = []
    for (family, list, projective) in FAMILIES, (method, _) in list()

        d = [diagnostics(projective, method, h, qref) for h in STEPS]
        I1 = [pi_defect(projective, method, h, pi1, PI_SPEC.loop) for h in STEPS[1:2]]
        I2 = [pi_defect(projective, method, h, pi2, PI_SPEC.surface) for h in STEPS[1:2]]
        push!(rows, (family = family, method = string(tableau(method).name),
            d = d, I1 = I1, I2 = I2))
    end

    mkpath(results_dir)
    open(joinpath(results_dir, "guiding-center-4d-orders.csv"), "w") do io
        println(io, "family,method,h,error,energy,momentum,constraint,I1,I2")
        for r in rows, (i, h) in enumerate(STEPS)

            I1 = i ≤ 2 ? r.I1[i] : NaN
            I2 = i ≤ 2 ? r.I2[i] : NaN
            d = r.d[i]
            println(io, join(
                (r.family, r.method, h, d.error, d.energy,
                    d.momentum, d.constraint, I1, I2), ","))
        end
    end

    # Every order is that of the first two time steps: at the smaller ones the methods of high
    # order reach the round-off floor, where a ratio carries no order.
    println("| family | method | error h=$(STEPS[1]) | order | ΔH | ΔPζ | ‖p-ϑ(q)‖∞ | ΔI₁ | order | ΔI₂ | order |")
    println("|:--|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|")
    for r in rows
        e = getfield.(r.d, :error)
        @printf("| %s | %s | %.2e | %.2f | %.2e | %.2e | %.2e | %.2e | %.2f | %.2e | %.2f |\n",
            r.family, r.method, e[1], order(e)[1], r.d[1].energy, r.d[1].momentum,
            r.d[1].constraint, r.I1[1], order(r.I1)[1], r.I2[1], order(r.I2)[1])
    end
end

end

let i = findfirst(==("--results-dir"), ARGS)
    GuidingCenter4dOrders.main(i === nothing ? "results" : ARGS[i + 1])
end
