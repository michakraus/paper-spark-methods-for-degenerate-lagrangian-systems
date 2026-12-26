using Test
using Logging

using SparkMethodsForDegenerateLagrangianSystems
const SPK = SparkMethodsForDegenerateLagrangianSystems
using SparkMethodsForDegenerateLagrangianSystems: integrate_partial, integrate_spark,
                                                  outcome_message, _failure_message,
                                                  QuietLogger, QUIET_LOG_COUNT, ReturnCode
using GeometricIntegrators
using GeometricIntegrators.SPARK
import GeometricIntegratorsBase as GIB
using GeometricProblems: LotkaVolterra2dSingular, LotkaVolterra2dSymmetric, GuidingCenter4d

# The outcome of a run of `integrate_partial` and `integrate_spark`: `err` is `nothing` exactly when
# the run's `retcode` is `Success`, the `retcode` of a run that ended early or failed a solve, and
# the steps after `last_good` hold the state of `last_good`.

# Diverges: GeometricSolvers returns `NONFINITE` after some 60 steps, and the run ends there.
function unstable_problem()
    LotkaVolterra2dSymmetric.iodeproblem(;
        timestep = LotkaVolterra2dSymmetric.Δt, timespan = (
            0, 100 * LotkaVolterra2dSymmetric.Δt))
end

# One Newton iteration does not meet `f_reltol = 1E-14` and `f_abstol = 0`, so every solve ends
# with `MAXITERS`, and the run goes on to its last step.
function maxiters_problem()
    LotkaVolterra2dSingular.iodeproblem(;
        timestep = LotkaVolterra2dSingular.Δt, timespan = (
            0, 5 * LotkaVolterra2dSingular.Δt))
end
const MAXITERS_OPTIONS = (max_iterations = 1, f_abstol = 0.0)

function gc_problem(constructor)
    constructor(; timestep = GuidingCenter4d.Δt,
        timespan = (0, 3 * GuidingCenter4d.Δt))
end

@testset "A diverging run ends early with Unstable" begin
    sol, last_good, err = integrate_partial(unstable_problem(), CMDVI())
    nt = ntime(sol)
    @test nt == 100
    @test 0 < last_good < nt
    @test err == ReturnCode.Unstable
    @test all(n -> all(isfinite, sol.q[n]), 0:last_good)
    @test all(n -> sol.q[n] == sol.q[last_good], (last_good + 1):nt)
    @test all(n -> sol.p[n] == sol.p[last_good], (last_good + 1):nt)
end

@testset "A run whose solves do not converge is a failure with MaxIters" begin
    sol, last_good, err = integrate_partial(maxiters_problem(), VPRKGauss(2);
        MAXITERS_OPTIONS...)
    @test last_good == 5
    @test err == ReturnCode.MaxIters
    @test sol.stats.nnonlinconvfail == 5
end

@testset "A converged run has no error: $(label)" for (label, problem, method) in (
    ("SPARKGLRK(1)", gc_problem(GuidingCenter4d.idaeproblem_spark), SPARKGLRK(1)),
    ("TableauVSPARKGLRKpSymmetric(1)", gc_problem(GuidingCenter4d.idaeproblem),
    TableauVSPARKGLRKpSymmetric(1)))
    sol, _, last_good, err = integrate_spark(problem, method)
    @test err === nothing
    @test last_good == 3
    @test sol.retcode == ReturnCode.Success
end

# A separable oscillator, which `SymplecticEulerA` steps without a solve. Its force turns `NaN` or
# throws from t = 0.5 on, the fifth step, and is the force of `:clean` before that.
function faulty_problem(kind)
    v(v, t, q, p, params) = (v .= p)
    function f(f, t, q, p, params)
        if t > 0.45
            kind === :nan && return (f .= NaN)
            kind === :throw && throw(DomainError(t, "the force is undefined here"))
        end
        f .= -q
    end
    PODEProblem(v, f, (0.0, 1.0), 0.1, [1.0], [0.5])
end

@testset "A step whose state holds a NaN, or that throws, is not good: $(kind)" for (kind, check) in (
    (:nan, err -> err == ReturnCode.Unstable), (:throw, err -> err isa DomainError))
    clean, = integrate_partial(faulty_problem(:clean), GIB.SymplecticEulerA())
    sol, last_good, err = integrate_partial(faulty_problem(kind), GIB.SymplecticEulerA())
    @test check(err)
    @test last_good == 4
    @test all(n -> sol.q[n] == clean.q[n] && sol.p[n] == clean.p[n], 0:last_good)
    @test all(n -> sol.q[n] == clean.q[last_good] && sol.p[n] == clean.p[last_good],
        (last_good + 1):ntime(sol))
end

@testset "A state with a NaN records no stages" begin
    problem = gc_problem(GuidingCenter4d.idaeproblem_spark)
    run = GIB.init(problem, SPARKGLRK(1); f_abstol = 1E-14, f_reltol = 1E-14)
    GIB.step!(run)
    D = length(run.solution.q[0])
    nonzero(stages) = count(key -> any(s -> any(!iszero, s[1]), stages[key]), keys(stages))

    # Each stage gets a value of its own, so that the test does not rest on the integrator
    # filling them.
    for (k, key) in enumerate(keys(GIB.internal(run.solstep))),
        (i, stage) in enumerate(getproperty(GIB.internal(run.solstep), key))

        stage .= k + i / 10
    end

    recorded = SPK._stage_series(GIB.internal(run.solstep), D, ntime(run.solution))
    SPK._record_stages!(recorded, run.solstep, 1)
    @test nonzero(recorded) == 8
    @test all(
        key -> all(
            i -> recorded[key][i][1] == getproperty(GIB.internal(run.solstep), key)[i],
            eachindex(recorded[key])),
        keys(recorded))

    skipped = SPK._stage_series(GIB.internal(run.solstep), D, ntime(run.solution))
    GIB.current(run.solstep).q[1] = NaN
    SPK._record_stages!(skipped, run.solstep, 1)
    @test nonzero(skipped) == 0
end

@testset "A removed keyword is refused, not caught" begin
    @test_throws r"^ArgumentError: verbosity is a" integrate_partial(
        maxiters_problem(), VPRKGauss(2); verbosity = 0)
end

@testset "The stages of each good step are recorded at its index" begin
    problem = gc_problem(GuidingCenter4d.idaeproblem_spark)
    _, stages, last_good, _ = integrate_spark(problem, SPARKGLRK(1))
    @test last_good == 3

    # A second run of the same problem and method, stepped by hand: its stages after step `n`
    # are the reference for entry `n` of each series.
    run = GIB.init(problem, SPARKGLRK(1); f_abstol = 1E-14, f_reltol = 1E-14)
    for n in 1:3
        GIB.step!(run)
        internal = GIB.internal(run.solstep)
        for key in keys(stages), i in eachindex(stages[key])

            @test isapprox(stages[key][i][n], getproperty(internal, key)[i];
                rtol = 8 * eps(), atol = 0)
            @test all(isfinite, stages[key][i][n])
        end
    end
    @test all(key -> !isempty(stages[key]), keys(stages))
    @test count(
        key -> any(s -> any(n -> any(!iszero, s[n]), 1:last_good), stages[key]),
        keys(stages)) > 0
end

# Julia boxes a variable that a closure captures and that is assigned after the closure exists; the
# callback then reads `stages` as `Any` at every step. Lowering names the closure's type
# `#record_stages#<n>` in the module that defines `integrate_spark`.
@testset "The callback of integrate_spark holds its stage series unboxed" begin
    callbacks = [getfield(SPK, name)
                 for name in names(SPK; all = true)
                 if startswith(string(name), "#record_stages#")]
    @test length(callbacks) == 1
    callback = Base.unwrap_unionall(only(callbacks))
    @test fieldnames(callback) == (:stages,)
    @test fieldtype(callback, :stages) !== Core.Box
end

@testset "The two forms of the page line" begin
    @test outcome_message(63, 100, ReturnCode.Unstable, 1) ==
          "Simulation crashed after 63 of 100 time steps: solver error – Unstable."
    @test outcome_message(5, 5, ReturnCode.MaxIters, 5) ==
          "Simulation completed all 5 time steps, but the nonlinear solver failed in 5 of them: MaxIters."
    @test _failure_message(DomainError(-1.0)) == "domain error"
    @test _failure_message(ErrorException("x")) == "ErrorException"
end

@testset "ReturnCode comes from a direct dependency" begin
    owner = parentmodule(ReturnCode)
    @test Base.identify_package(SPK, string(nameof(owner))) == Base.PkgId(owner)
end

# `run_spark` calls `integrate_spark` and `make_plots` of the module that includes
# `src/common.jl`. This module adds a method of `integrate_spark` for a problem that carries its
# options, and a `make_plots` that counts its calls.
module RunSparkPage
include(joinpath(@__DIR__, "..", "..", "src", "common.jl"))

struct WithOptions{P, O}
    problem::P
    options::O
end
integrate_spark(p::WithOptions, method) = integrate_spark(p.problem, method; p.options...)

const PLOTS = Ref(0)
make_plots(args...) = (PLOTS[] += 1; nothing)
end

# The text that `run_spark` writes to `stdout`, and the messages of its own warnings.
function page_of_run(problem, method)
    logger = Test.TestLogger()
    page = mktempdir() do dir
        path = joinpath(dir, "page.md")
        open(path, "w") do io
            redirect_stdout(io) do
                with_logger(logger) do
                    RunSparkPage.run_spark(
                        problem, method, joinpath(dir, "figures"), "run",
                        ".png", nothing)
                end
            end
        end
        read(path, String)
    end
    (page, [r.message for r in logger.logs if r._module === RunSparkPage])
end

@testset "run_spark writes one page line and one warning for a run with an error" begin
    problem = RunSparkPage.WithOptions(gc_problem(GuidingCenter4d.idaeproblem_spark),
        MAXITERS_OPTIONS)
    plots_before = RunSparkPage.PLOTS[]
    page, warnings = page_of_run(problem, SPARKGLRK(1))
    message = "Simulation completed all 3 time steps, but the nonlinear solver failed in 3 of them: MaxIters."
    @test occursin("**$(message)**", page)
    @test count("Simulation", page) == 1
    @test warnings == [message]
    @test RunSparkPage.PLOTS[] == plots_before + 1
end

@testset "run_spark writes no page line for a run without an error" begin
    plots_before = RunSparkPage.PLOTS[]
    page, warnings = page_of_run(gc_problem(GuidingCenter4d.idaeproblem_spark), SPARKGLRK(1))
    @test !occursin("Simulation", page)
    @test isempty(warnings)
    @test RunSparkPage.PLOTS[] == plots_before + 1
end

@testset "The filter drops GeometricIntegratorsBase's warnings, and they exist" begin
    from_gib(logger) = count(r -> nameof(r._module) === :GeometricIntegratorsBase, logger.logs)

    bare = Test.TestLogger()
    with_logger(bare) do
        integrate_partial(maxiters_problem(), VPRKGauss(2); MAXITERS_OPTIONS...)
    end
    @test from_gib(bare) ≥ 1

    inner = Test.TestLogger()
    count_before = QUIET_LOG_COUNT[]
    with_logger(QuietLogger(inner)) do
        integrate_partial(maxiters_problem(), VPRKGauss(2); MAXITERS_OPTIONS...)
    end
    @test from_gib(inner) == 0
    @test QUIET_LOG_COUNT[] - count_before == from_gib(bare)
end
