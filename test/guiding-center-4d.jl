using Test

include(joinpath(@__DIR__, "..", "src", "guiding-center-4d.jl"))

using .GuidingCenter4dSPARK: PI_SPEC, NLOOP, NSURFACE, T_POINCARE_2ND, run_poincare,
                             integrate_partial,
                             invariant_error, tableaus_spark_glrk,
                             tableaus_vspark_symmetric_projection
using GeometricProblems.GuidingCenter4d: idaeproblem, idaeproblem_spark, Δt

# The wiring of the 4d guiding-centre problem: that both index-2 problems run under a method of
# each kind, that the module's calibrated loop count reaches `run_poincare` through `PI_SPEC`, and
# that a count the spec does not name keeps the default. The physics is asserted upstream, in the
# GeometricProblems test suite.

const NT_TEST = 3

const problems = (
    "variational IDAE" => (idaeproblem(; timestep = Δt, timespan = (0.0, NT_TEST * Δt)),
        tableaus_vspark_symmetric_projection()[1]),
    "SPARK-split IDAE" =>
        (idaeproblem_spark(; timestep = Δt, timespan = (0.0, NT_TEST * Δt)),
            tableaus_spark_glrk()[1])
)

@testset "PI_SPEC carries the calibrated loop count" begin
    @test PI_SPEC.nloop == 400
    @test PI_SPEC.nloop != NLOOP
    @test get(PI_SPEC, :nsurface, NSURFACE) == NSURFACE
    @test get(PI_SPEC, :t_2nd, T_POINCARE_2ND) == T_POINCARE_2ND
end

@testset "Integration — $(label)" for (label, (problem, run)) in problems
    sol, last_good, err = integrate_partial(problem, run[1])
    @test err === nothing
    @test last_good == NT_TEST
    @test sol.q[end] != sol.q[begin]
end

@testset "Poincaré invariants — $(label)" for (label, (problem, run)) in problems
    # Counts given through the spec, not as keywords: this is the path the calibrated `nloop` of
    # `PI_SPEC` takes. 45 = 9·10/2 is a Padua number. The wrapped constructors record the counts
    # that `run_poincare` passes them.
    counts = Int[]
    spec = merge(PI_SPEC,
        (nloop = 16, nsurface = 45,
            first = n -> (push!(counts, n); PI_SPEC.first(n)),
            second = n -> (push!(counts, n); PI_SPEC.second(n))))

    mktempdir() do dir
        redirect_stdout(devnull) do
            run_poincare(spec, problem, :test, (run,), dir)
        end
        @test counts == [16, 45]
        @test isfile(joinpath(dir, run[2] * "_poincare_1st.png"))
        @test isfile(joinpath(dir, run[2] * "_poincare_2nd.png"))
    end

    _, Is, last_good, ntotal = invariant_error(PI_SPEC.first(16), problem, run[1], PI_SPEC.loop)
    @test last_good == ntotal == NT_TEST
    @test all(isfinite, Is)
    @test !iszero(Is[begin])
end
