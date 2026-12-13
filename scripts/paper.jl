# The numerical experiments of the paper "SPARK Methods for Degenerate Lagrangian Systems": the
# long-time behaviour of energy and constraint, the conservation of the first and second Poincaré
# invariant, and the order of convergence of each family of methods in the paper, for the
# Lotka-Volterra model and the massless charged particle.
#
#     julia --project scripts/paper.jl [--runs-dir runs] [--results-dir results] [--quick]
#                                      [convergence] [long] [poincare]
#
# `runs/` receives one CSV file per experiment, `results/` the figures (PDF). The names of the parts
# select which to run; none runs all three, and any other argument stops the script. The long-time
# and convergence parts run each family with three stage numbers (s = 1, 2, 3; Lobatto s = 2, 3, 4),
# the Poincaré part with the first two (s = 1, 2; Lobatto s = 2, 3). `--quick` shortens the
# long-time and Poincaré intervals, the loop and surface sample counts and the list of step sizes,
# and runs the Poincaré part with the first stage number only, to check the wiring; its numbers mean
# nothing.

using CairoMakie
using DelimitedFiles
using GeometricIntegrators
using GeometricIntegrators.SPARK
using GeometricProblems
using Printf

import SparkMethodsForDegenerateLagrangianSystems as SPK

function option(name, default)
    i = findfirst(==(name), ARGS)
    i === nothing && return default
    i < length(ARGS) || error("$name takes a directory")
    ARGS[i + 1]
end

const RUNS_DIR = option("--runs-dir", "runs")
const RESULTS_DIR = option("--results-dir", "results")
const QUICK = "--quick" in ARGS

# Every argument that is neither an option nor the value of one names a part. A misspelt part or
# option stops the script, where it would otherwise run all three parts for hours.
const ALL_PARTS = ("convergence", "long", "poincare")
const VALUED = ("--runs-dir", "--results-dir")
const PARTS = [a
               for (i, a) in enumerate(ARGS)
               if a != "--quick" && a ∉ VALUED && (i == 1 || ARGS[i - 1] ∉ VALUED)]
for p in PARTS
    p in ALL_PARTS || error("unknown argument $p; the parts are $(join(ALL_PARTS, ", "))")
end
const RUN = isempty(PARTS) ? ALL_PARTS : Tuple(PARTS)

mkpath(RUNS_DIR)
mkpath(RESULTS_DIR)

SPK.quiet_solver_warnings!()

# Each system in two gauges. In the singular ones a component of ϑ vanishes, the class of
# Lagrangians of the companion paper on symplectic Runge-Kutta methods, where the multiplier of the
# projection vanishes and all projective methods built on one tableau coincide. The symmetric and
# standard gauges lie outside that class, and there the projections differ.
const PROBLEMS = (
    (label = "lv_singular", P = GeometricProblems.LotkaVolterra2dSingular),
    (label = "lv_symmetric", P = GeometricProblems.LotkaVolterra2dSymmetric),
    (label = "mcp_singular", P = GeometricProblems.MasslessChargedParticleSingular),
    (label = "mcp_standard", P = GeometricProblems.MasslessChargedParticle)
)

# The families of the paper, with the problem constructor each needs. The SPARK methods of
# Sections 2 and 3 split the force into f = -∇H and the constraint force g = ∇ϑᵀλ, and take the
# `idaeproblem_spark` form; the projective methods of Section 4 evaluate the full force
# f = ∇ϑᵀv - ∇H at their internal stages, and take the `idaeproblem` form. Passing the projective
# methods the `idaeproblem_spark` form integrates other dynamics. The stage numbers select the
# tableaus of order 2, 4 and 6: s = 1, 2, 3 for Gauss-Legendre and s = 2, 3, 4 for Lobatto. VPRK
# has order s + 1 for odd s and s for even s on these DAEs.
const FAMILIES = (
    (label = "vprk", name = "VPRK", method = SPARKGLVPRK, stages = 1:3, form = :spark),
    (label = "glrk", name = "Gauss-Legendre SPARK",
        method = SPARKGLRK, stages = 1:3, form = :spark),
    (label = "lobatto", name = "Lobatto SPARK",
        method = SPARKLobABC, stages = 2:4, form = :spark),
    (label = "pmidpoint", name = "midpoint projection",
        method = TableauVSPARKGLRKpMidpoint, stages = 1:3, form = :full),
    (label = "psymmetric", name = "symmetric projection",
        method = TableauVSPARKGLRKpSymmetric, stages = 1:3, form = :full),
    (label = "plobatto", name = "Lobatto IIIA-IIIB projection",
        method = TableauVSPARKGLRKpLobattoIIIAIIIB, stages = 1:3, form = :full),
    (label = "pinternal", name = "internal stage projection",
        method = TableauVSPARKGLRKpInternal, stages = 1:3, form = :full),
    (label = "pmodinternal", name = "modified internal stage projection",
        method = TableauVSPARKGLRKpModifiedInternal, stages = 1:3, form = :full)
)

function problem(P, form; kwargs...)
    form === :spark ? P.idaeproblem_spark(; kwargs...) : P.idaeproblem(; kwargs...)
end

const Δt = 0.1
const NT_LONG = QUICK ? 200 : 100_000
const NT_POINCARE = QUICK ? 20 : 1000
const T_2ND = QUICK ? 1.0 : SPK.T_POINCARE_2ND
# The loop of the charged particle deforms so much by t = 100 that the Fourier quadrature of I₁
# with SPK.NLOOP = 200 points limits the error to 1e-6 to 1e-5 for every method; with 800 points the
# projective methods and the 2-stage Lobatto SPARK method in the singular gauge reach 1e-14 to 1e-13.
const NLOOP = QUICK ? 16 : 800
const NSURFACE = QUICK ? 45 : SPK.NSURFACE

function oneform(prob, q)
    p = zero(q)
    equation(prob).ϑ(p, 0.0, q, zero(q), parameters(prob))
    p
end

relerr(x) = abs.((x .- x[begin]) ./ x[begin])

function writecsv(file, header, rows)
    open(joinpath(RUNS_DIR, file), "w") do io
        println(io, join(header, ","))
        for r in rows
            println(io, join(r, ","))
        end
    end
end

# ---------------------------------------------------------------------------------------------
# Long-time behaviour: relative energy error and constraint violation |p - ϑ(q)| over NT_LONG
# steps, every 10th step written out.

function long_time()
    rows = []
    for pr in PROBLEMS, fam in FAMILIES, s in fam.stages
        prob = problem(pr.P, fam.form; timestep = Δt, timespan = (0.0, Δt * NT_LONG))
        par = parameters(prob)
        time = @elapsed sol, lg, _ = SPK.integrate_partial(prob, fam.method(s))
        ts = [sol.t[n] for n in 0:lg]
        H = relerr([pr.P.hamiltonian(0.0, sol.q[n], par) for n in 0:lg])
        ϕ = [maximum(abs, sol.p[n] .- oneform(prob, sol.q[n])) for n in 0:lg]
        writedlm(joinpath(RUNS_DIR, "energy_$(pr.label)_$(fam.label)$(s).csv"),
            hcat(ts[1:10:end], H[1:10:end], ϕ[1:10:end]), ',')
        push!(rows, (pr.label, fam.label, s, lg, NT_LONG, maximum(H),
            maximum(ϕ), round(time; digits = 1)))
        @printf("%-13s %-13s s=%d  steps %6d/%d  energy %.2e  constraint %.2e  (%.1f s)\n",
            pr.label, fam.label, s, lg, NT_LONG, maximum(H), maximum(ϕ), time)
        flush(stdout)
    end
    writecsv("long_time.csv",
        ("problem", "family", "stages", "steps", "nt",
            "energy_error", "constraint_error", "seconds"), rows)
end

# One figure per problem and quantity: one panel per family, one line per stage number.
function plot_long_time()
    for pr in PROBLEMS, (col, quantity) in ((2, "energy"), (3, "constraint"))

        fig = Figure(size = (1000, 1100))
        for (k, fam) in enumerate(FAMILIES)
            ax = Axis(fig[cld(k, 2), mod1(k, 2)]; title = fam.name, xlabel = "t",
                ylabel = quantity == "energy" ? "relative energy error" : "|p - ϑ(q)|", yscale = log10)
            for s in fam.stages
                d = readdlm(joinpath(RUNS_DIR, "energy_$(pr.label)_$(fam.label)$(s).csv"), ',')
                keep = d[:, col] .> 0
                any(keep) && lines!(ax, d[keep, 1], d[keep, col]; label = "s = $s")
            end
            axislegend(ax; position = :rb)
        end
        save(joinpath(RESULTS_DIR, "$(quantity)_$(pr.label).pdf"), fig)
    end
end

# ---------------------------------------------------------------------------------------------
# Poincaré invariants: relative error of I₁ over t ∈ [0, Δt·NT_POINCARE] and of I₂ over
# t ∈ [0, T_2ND]. The loop and the surface live in configuration space; their momenta are seeded
# with ϑ(q), and the invariants are those of the problem's own one- and two-form.

const STAGES_POINCARE = QUICK ? (s -> s[1:1]) : (s -> s[1:2])

function poincare()
    rows = []
    for pr in PROBLEMS
        P = pr.P
        invariants = (("I1", P.poincare_invariant_1st(NLOOP), P.f_loop, nothing),
            ("I2", P.poincare_invariant_2nd(NSURFACE), P.f_surface, T_2ND))
        for fam in FAMILIES, s in STAGES_POINCARE(fam.stages),
            (name, pinv, init, horizon) in invariants
            prob = problem(P, fam.form; timestep = Δt, timespan = (0.0, Δt * NT_POINCARE))
            time = @elapsed result = SPK.invariant_error(pinv, SPK._horizon(prob, horizon), fam.method(s), init)
            if result === nothing
                push!(rows, (pr.label, fam.label, s, name, 0, NaN, NaN))
                continue
            end
            ts, Is, lg, _ = result
            e = relerr(Is)
            writedlm(joinpath(RUNS_DIR, "poincare_$(name)_$(pr.label)_$(fam.label)$(s).csv"), hcat(ts, e), ',')
            push!(rows, (pr.label, fam.label, s, name, lg, ts[end], maximum(e)))
            @printf("%-13s %-13s s=%d  %s  steps %5d  t=%6.1f  max rel. error %.2e  (%.1f s)\n",
                pr.label, fam.label, s, name, lg, ts[end], maximum(e), time)
            flush(stdout)
            GC.gc()
        end
    end
    writecsv("poincare.csv",
        ("problem", "family", "stages", "invariant",
            "steps", "t_end", "max_relative_error"),
        rows)
end

function plot_poincare()
    for pr in PROBLEMS, name in ("I1", "I2")

        fig = Figure(size = (800, 480))
        ax = Axis(fig[1, 1]; xlabel = "t",
            ylabel = "relative error of I" * (name == "I1" ? "₁" : "₂"),
            yscale = log10)
        for fam in FAMILIES
            s = last(STAGES_POINCARE(fam.stages))
            file = joinpath(RUNS_DIR, "poincare_$(name)_$(pr.label)_$(fam.label)$(s).csv")
            isfile(file) || continue
            d = readdlm(file, ',')
            keep = d[:, 2] .> 0
            lines!(ax, d[keep, 1], d[keep, 2]; label = "$(fam.name), s = $s")
        end
        Legend(fig[1, 2], ax)
        save(joinpath(RESULTS_DIR, "poincare_$(name)_$(pr.label).pdf"), fig)
    end
end

# ---------------------------------------------------------------------------------------------
# Order of convergence: error at t = 10 against a reference from the explicit ODE form of the same
# problem, integrated with the 8-stage Gauss method at Δt = 1e-3, which is independent of the
# method under test. The order is the least-squares slope of log(error) against log(Δt); errors
# at the round-off floor carry no order and are left out of the fit.

const T_CONV = 10.0
const DTS = QUICK ? [0.2, 0.1] : [0.2, 0.1, 0.05, 0.025, 0.0125]
const ROUNDOFF = 1e-12

function reference(P)
    ode = P.odeproblem(timestep = 1e-3, timespan = (0.0, T_CONV))
    sol = integrate(ode, Gauss(8))
    sol.q[end]
end

function slope(h, e)
    fit = e .> ROUNDOFF
    x = log.(h[fit])
    y = log.(e[fit])
    sum((x .- sum(x) / length(x)) .* (y .- sum(y) / length(y))) /
    sum((x .- sum(x) / length(x)) .^ 2)
end

function convergence()
    rows = []
    for pr in PROBLEMS
        qref = reference(pr.P)
        for fam in FAMILIES, s in fam.stages

            errs = map(DTS) do h
                prob = problem(pr.P, fam.form; timestep = h, timespan = (0.0, T_CONV))
                sol, _, err = SPK.integrate_partial(prob, fam.method(s))
                err === nothing || return NaN
                maximum(abs, sol.q[end] .- qref)
            end
            order = slope(DTS, errs)
            push!(rows, (pr.label, fam.label, s, order, errs...))
            @printf("%-13s %-13s s=%d  order %.2f  errors %s\n",
                pr.label, fam.label, s, order,
                join((@sprintf("%.2e", e) for e in errs), " "))
            flush(stdout)
        end
    end
    writecsv(
        "convergence.csv", (
            "problem", "family", "stages", "order", ("error_dt=$h" for h in DTS)...), rows)
end

"convergence" in RUN && convergence()
"long" in RUN && (long_time(); plot_long_time())
"poincare" in RUN && (poincare(); plot_poincare())
