# Known issues

### K1 · The tableau tests count a `DomainError` as a pass

- **Location:** `test/tableau_lists.jl` `function test_tableaus(`
- **Evidence:** Each `@test` in `test_tableaus` integrates one method for one step. It returns
  `true` when `integrate` throws a `DomainError`, and it checks nothing about the result when
  `integrate` returns. A method that always leaves the domain of the logarithm therefore passes.
  ```julia
  @test begin
      try
          integrate(problem, method; f_abstol = 1E-14, f_reltol = 1E-14)
      catch ex
          isa(ex, DomainError) || rethrow(ex)
      end
      true
  end
  ```
- **Kind:** missing test
- **Found:** 2026-09-27

### K3 · The stage series of `integrate_spark` are zero for an IDAE run

- **Location:** `src/common.jl` `function _record_stages!(`
- **Evidence:** `_record_stages!` copies the stages out of `internal(solstep)`.
  GeometricIntegrators fills them only in
  `copy_internal_variables!(solstep::SolutionStep{PDAE}, cache::IntegratorCacheSPARK)`, at
  `src/spark/integrators_spark_common.jl:23` in 0.20.0 as in 0.21.1, so an IDAE run leaves every
  series zero, on GeometricIntegrators 0.20 as on 0.21. GeometricIntegrators issue #319 reports
  the cause, and a release with its fix fixes this entry. In the package's environment,
  ```julia
  using SparkMethodsForDegenerateLagrangianSystems: integrate_spark
  using GeometricIntegrators.SPARK
  using GeometricProblems: GuidingCenter4d
  problem = GuidingCenter4d.idaeproblem_spark(; timestep = GuidingCenter4d.Δt,
      timespan = (0, 3 * GuidingCenter4d.Δt))
  sol, stages, last_good, err = integrate_spark(problem, SPARKGLRK(1))
  count(key -> any(s -> any(n -> any(!iszero, s[n]), 1:last_good), stages[key]), keys(stages))
  ```
  gives `0` on GeometricIntegrators 0.21.1, with `last_good == 3` and `err === nothing`.
- **Kind:** upstream
- **Found:** 2026-12-13

### K4 · An exception of the problem's functions at t = 0 propagates out of `integrate_partial`

- **Location:** `src/common.jl` `function integrate_partial(`
- **Evidence:** `integrate_partial` and `integrate_spark` call `GIB.init` outside the `try` that
  turns an exception into `err`, and `GIB.init` evaluates the problem's functions at the initial
  state. An exception there therefore propagates and is not returned as `err`, so a page that
  runs such a problem fails its job. In the test environment,
  ```julia
  using SparkMethodsForDegenerateLagrangianSystems: integrate_partial
  using GeometricIntegrators
  import GeometricIntegratorsBase as GIB
  v(v, t, q, p, params) = (v .= p)
  f(f, t, q, p, params) = throw(DomainError(t, "the force is undefined here"))
  integrate_partial(PODEProblem(v, f, (0.0, 1.0), 0.1, [1.0], [0.5]), GIB.SymplecticEulerA())
  ```
  raises `DomainError with 0.0`, and `GIB.init` alone on the same problem raises it too. The
  same holds on `cb66c94`, where `integrate_partial` builds the integrator outside the `try` as
  well.
- **Kind:** defect
- **Found:** 2026-12-13; the spec's requirement "The outcome of a run is its retcode" places
  `GIB.init` outside any `try`

### K6 · The count of failed solves on a page line differs between two runs of the same solver code

- **Location:** `src/common.jl` `message = outcome_message(`
- **Evidence:** Documentation runs 49052015402 (on `094882f`) and 49059328989 (on `6d6e0c6`)
  each change 84 outcome lines against the published pages. 51 of the lines agree. 32 differ in
  the count K of "the nonlinear solver failed in K of them", and 2 exist in one run only: the line
  of `LobattoIIIAIIIB(5)pSymmetric` (K = 1) in 49052015402 and that of `GLRK(2)pSymmetric`
  (K = 1) in 49059328989. All 34 are on the pages `massless-charged-particle-spark-plobatto2`,
  `-pmidpoint` and `-psymmetric`; for example `GLRK(2)pModifiedLobattoIIIAIIIB(2)` 14 and 16,
  `LobattoIIIBIIIA(5)pModifiedLobattoIIIAIIIB(2)` 9 and 1. The `src/` of the two commits differs
  only in the binding of `ReturnCode` (`git diff 094882f 6d6e0c6 -- src`), which does not reach
  `stats.nnonlinconvfail`. Their `Project.toml` and `test/Project.toml` differ only in the entry of
  GeometricSolutions and in a comment of `Project.toml`. The bound of GeometricSolutions, `"0.7.4"`,
  is the one that GeometricIntegratorsBase 0.8 sets, so it admits every version that the resolver
  could pick before. A third run, 49067323636 (on
  `626d748`), again changes 84 lines. Against
  49059328989, 57 agree, 25 differ in K, and 4 exist in one run only: `LobattoIIIABD(3)` of
  `guiding-center-4d-spark-lobspark` (K = 1) and `GLRK(2)pSymmetric` (K = 1) in 49059328989,
  `LobattoIIIABD(2)` of the same page (K = 6) and `LobattoIIIAIIIB(5)pSymmetric` (K = 1) in
  49067323636. The 25 are on the pages `massless-charged-particle-spark-glvprk`, `-pinternal` and
  `-pmidpoint`; for example `GLRK(4)pInternal` 47 and 32, `GLVPRK(4)` 6 and 1. The `src/` of
  `6d6e0c6` and `626d748` differs only in the construction of the stage series of
  `integrate_spark`, which takes their shape from a run that is never stepped, and in the text of
  the info line of `run_list` (`git diff 6d6e0c6 626d748 -- src`); neither runs a solve. A fourth
  run, 49075514484 (on `5ecb564`), changes 87 lines. Against 49067323636, 65 agree, 19 differ in
  K, and 3 exist in 49075514484 only: `LobattoIIIABC(4)`, `LobattoIIIABC(5)` and
  `LobattoIIIABD(5)` of `massless-charged-particle-spark-lobspark` (each K = 1). The 19 are on the
  pages `massless-charged-particle-spark-lobspark` and `-plobatto2`; for example
  `LobattoIIIBIIIA(5)pModifiedLobattoIIIAIIIB(2)` 1 and 9, `LobattoIIIABC(2)` 17 and 13. The
  `src/` and `test/` of `626d748` and `5ecb564` differ only in `test/runtests.jl`
  (`git diff 626d748 5ecb564 -- src test`), which the pages do not run. A fifth run, 49081317194
  (on `7cadc15`), again changes 84 lines. Against 49075514484, 59 agree, 24 differ in K, and 5
  exist in one run only: `LobattoIIIABD(2)` of `guiding-center-4d-spark-lobspark` (K = 6) and
  `LobattoIIIABC(4)`, `LobattoIIIABC(5)` and `LobattoIIIABD(5)` of
  `massless-charged-particle-spark-lobspark` (each K = 1) in 49075514484, `LobattoIIIABD(3)` of
  `guiding-center-4d-spark-lobspark` (K = 1) in 49081317194. The 24 are on the pages
  `massless-charged-particle-spark-lobspark`, `-pinternal` and `-plobatto2`; for example
  `GLRK(4)pInternal` 32 and 47, `LobattoIIIBIIIA(5)pModifiedLobattoIIIAIIIB(2)` 9 and 1. No crash
  line differs. The `src/` and `test/` of `5ecb564` and `7cadc15` differ only in a comment of
  `src/common.jl` (`git diff 5ecb564 7cadc15 -- src test`). All five runs are on
  `ubuntu-latest` with Julia `1`; the cause (the runner's hardware, a resolved version, or the
  solver's sensitivity at `f_abstol = 1E-14`) is not measured.
- **Kind:** not verified
- **Found:** 2026-12-13
