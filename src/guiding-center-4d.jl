module GuidingCenter4dSPARK

const Δt = 0.1
const nt = 10000

# The Poincaré invariants advect a few hundred trajectories per method instead of one, so they
# run over a correspondingly shorter time interval — at the same time step.
const nt_poincare = 1000

const PLOT_DIR = "figures"
const SYMP_DIR = "symplecticity"

using GeometricIntegrators

using GeometricProblems.GuidingCenter4d
using GeometricProblems.GuidingCenter4d: plot_solution, plot_phase_portrait, plot_traces

# Phase space parameterisations and invariant constructors, all supplied by GeometricProblems:
# `f_loop`/`f_surface` are the curve and the surface the invariants are taken over,
# `poincare_invariant_1st`/`_2nd` build them over the problem's one- and two-form. Read by
# the `run_poincare_*` wrappers of `tableau_lists.jl`.
#
# The loop takes 400 points rather than the default 200. On the exact flow (Gauss(4),
# h = 0.05) the relative change of I₁ over t ∈ [0, 100] is the quadrature error alone:
#
#     loop points   100       200       400       800
#     ΔI₁/I₁        9.5e-12   5.3e-12   2.5e-12   1.6e-12
#
# The smallest defect that converges at an integer order at Δt = 0.1 is 3.0e-11 (Lobatto
# IIIA-IIIB(4) with the modified Lobatto IIIA-IIIB projection, t ∈ [0, 10]), so 400 points keep
# the quadrature a factor 12 below it. The surface keeps the defaults, 351 points over
# t ∈ [0, 20]: there the exact flow changes I₂ by 1.4e-12, and by at most 6e-11 over
# t ∈ [0, 100] for 91 to 561 points.
const PI_SPEC = (loop = GuidingCenter4d.f_loop,
    surface = GuidingCenter4d.f_surface,
    first = GuidingCenter4d.poincare_invariant_1st,
    second = GuidingCenter4d.poincare_invariant_2nd,
    nloop = 400)

include("common.jl")
include("tableau_lists.jl")

function make_plots(sol, stages, equ, dir, file, fig_suff, last_good)
    if !isdir(dir)
        mkdir(dir)
    end

    ntplot = last_good ≥ ntime(sol) ? (:auto) : last_good

    _save_plot(
        () -> plot_solution(sol, equ; latex = false, nt = ntplot), dir, file, "", fig_suff)
    _save_plot(() -> plot_phase_portrait(sol; latex = false, nt = ntplot),
        dir, file, "_solution", fig_suff)
    _save_plot(() -> plot_traces(sol, equ; latex = false, nt = ntplot),
        dir, file, "_traces", fig_suff)

    _plot(sol, stages, equ, dir, file, fig_suff, last_good)
end

export run_list

end
