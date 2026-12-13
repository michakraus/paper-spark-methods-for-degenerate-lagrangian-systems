# Known issues

### K1 · The tableau tests count a `DomainError` as a pass

- **Location:** `test/tableau_lists.jl:39`
- **Evidence:** Each `@test` in `test_tableaus` integrates one method for one step. It returns
  `true` when `integrate` throws a `DomainError`, and it checks nothing about the result when
  `integrate` returns. A method that always leaves the domain of the logarithm therefore passes.
  ```julia
  @test begin
      try
          integrate(problem, method; f_abstol = 1E-14, f_reltol = 1E-14,
                                     verbosity = 0)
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
