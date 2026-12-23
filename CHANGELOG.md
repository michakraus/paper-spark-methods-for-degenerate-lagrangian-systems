# Changelog

All notable changes to SparkMethodsForDegenerateLagrangianSystems.jl are recorded here. The format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

This record starts with this file. The repository has earlier history: releases v0.1.0, v0.1.1,
v0.1.2, v0.2.0 and v0.3.0 have no entries here.

**When a measured number changes, the entry says why** — a fix, a dependency bump, a different
tolerance, a different machine. A results table that silently differs from last month's is the
failure this prevents.

## [Unreleased]

### Added

- **ExplicitImports quality checks run in the `core` test group.**
  `test/quality/explicit_imports.jl` runs `test_explicit_imports` on
  `SparkMethodsForDegenerateLagrangianSystems` (stale explicit imports, owner and public-API
  checks for explicit imports and qualified accesses, and self-qualified accesses;
  `no_implicit_imports` is disabled because the source uses implicit `using`), with
  `ExplicitImports = "1.15"` in `test/Project.toml`.
- **A third problem: guiding-centre dynamics in 4d, `GuidingCenter4dSPARK`.** It runs every SPARK
  and projective SPARK family of the other two problems on `GeometricProblems.GuidingCenter4d`, an
  axisymmetric tokamak field in Cartesian coordinates q = (x₁, x₂, x₃, u), whose one-form
  ϑ = (A + u b, 0) is not polarised. Parameters B₀ = 20, R₀ = 1, qₛ = 2, μ = 0.05, initial
  condition q₀ = (1.1, 0.47, 0.15, 0.3), a trapped orbit; Δt = 0.1, 10000 steps on the trajectory
  pages and 1000 for the Poincaré invariants. New files: `src/guiding-center-4d.jl`,
  `weave/guiding-center-4d.jl` and its eight pages, the `gc4d` target of the `Makefile`, the
  section of `docs/make.jl` and `docs/src/index.md`, and the problem in `docs/weave.jl`,
  `docs/Makefile` and the matrix of `Documenter.yml`. GeometricProblems 0.10.4, the floor of its
  `[compat]` bound, is the first release with the problem.
- **`run_poincare` takes a problem's own `nloop`, `nsurface` and `t_2nd` from its `PI_SPEC`**,
  and falls back to `NLOOP`, `NSURFACE` and `T_POINCARE_2ND`. The guiding-centre problem sets
  `nloop = 400`. On the exact flow (Gauss(4), h = 0.05), the relative change of I₁ over
  t ∈ [0, 100] is 9.5e-12, 5.3e-12, 2.5e-12 and 1.6e-12 for 100, 200, 400 and 800 loop points. The
  surface keeps 351 points over t ∈ [0, 20], where the exact flow changes I₂ by 1.4e-12, and by
  at most 6e-11 over t ∈ [0, 100] for 91 to 561 points.
- **`scripts/guiding-center-4d-orders.jl` measures every method of the eight pages on the
  guiding-centre problem**: the error at t = 10 against Gauss(8) at h = 1e-3 for
  h = 0.1, 0.05, 0.025, the relative errors of H and Pζ, the residual ‖p − ϑ(q)‖∞, and the
  relative change of I₁ (400 points) and I₂ (351 points) over t ∈ [0, 10] for h = 0.1, 0.05. It
  writes a CSV file into `--results-dir` (default `results/`) and prints a table.
  Measured twice, 108 methods each time, every run complete: with GeometricIntegrators 0.19.1
  and GeometricProblems at commit b6bc19ff, and with GeometricIntegrators 0.20.0 and
  GeometricProblems at commit 6c346479, both of JuliaGNI/GeometricProblems.jl#139. The two tables
  agree in every printed digit. Release 0.10.4 evaluates the right-hand sides on tuples rather than
  arrays; the measurements are not repeated with 0.10.4. The orders
  are those between h = 0.1 and 0.05:
  - **No method conserves I₁ or I₂ on this problem.** Every defect more than ten times the
    round-off floor (about 1e-13 for I₁, 1e-12 for I₂) falls with h at an integer order. The
    orders are those of I₁; I₂ reaches its floor sooner, and its order differs by up to 0.8:
    - GLRK(s) SPARK at 2s for s = 1, 2, 3 (1.2e-2, 3.3e-6, 4.7e-11 at h = 0.1), and the Lobatto
      IIIA-IIIB-IIIC and IIIA-IIIB-IIID SPARK methods with s stages at 2s - 2 for s = 2, 3, 4;
    - GLVPRK(1, 2) at 2 and GLVPRK(3, 4) at 4;
    - the internal-stage and midpoint projections at 2, 4, 4 and 6, for GLRK(s) with s = 1 to 4,
      and the midpoint projections of the Lobatto bases with s = 2 to 5 at the same orders;
    - the Lobatto IIIA-IIIB, IIIB-IIIA and symmetric projections at 4 and 6 for GLRK(1, 2) and
      the Lobatto bases with s = 2, 3, and at the floor for larger s. The modified Lobatto
      projections of the Lobatto bases are the exception: 4, 5 and 6 for s = 2, 3, 4.

    I₁ and I₂ have the same defect to within 2 % for every method above the floor.
  - **The constraint residual is 5e-15 to 7e-14 for every method except GLVPRK**, whose residual
    is 5.4e-3, 1.2e-3, 1.8e-7 and 2.9e-8 for s = 1 to 4.
  - **The error in q converges at the order of the invariant defect** for the SPARK, GLVPRK,
    internal-stage and midpoint methods wherever it exceeds 1e-11 at h = 0.1, so the order is
    lower than that of the base tableau for GLVPRK(2) to (4), for the projections of GLRK(3) and
    for the midpoint projections of the Lobatto bases with s = 4. For the Lobatto and symmetric
    projections of GLRK(1, 2) and of the Lobatto bases with s = 2, 3, the error converges one or
    two orders below the defect: at 2 and 4 for GLRK(1) and GLRK(2), where the defect converges
    at 4 and 6.
- **`scripts/paper.jl` runs the numerical experiments of the paper.** Run it with
  `julia --project scripts/paper.jl [convergence] [long] [poincare]`; no part name runs all three.
  It takes `--runs-dir` (default `runs`), `--results-dir` (default `results`) and `--quick`, which
  shortens the long-time and Poincaré intervals, the loop and surface sample counts and the list of
  step sizes, and runs `poincare` with the first stage number only, to check the wiring; its numbers
  mean nothing. Any other argument stops the script. It writes CSV files to `runs/` and PDF figures
  to `results/`. Eight method families (VPRK = `SPARKGLVPRK`, Gauss-Legendre SPARK = `SPARKGLRK`,
  Lobatto SPARK = `SPARKLobABC`, and the projective VSPARK methods with midpoint, symmetric,
  Lobatto IIIA-IIIB, internal stage and modified internal stage projection) run on four problems:
  `LotkaVolterra2dSingular`, `LotkaVolterra2dSymmetric`, `MasslessChargedParticleSingular` and
  `MasslessChargedParticle`. `long` and `convergence` run each family with s = 1, 2, 3 (Lobatto
  SPARK s = 2, 3, 4), `poincare` with s = 1, 2 (Lobatto SPARK s = 2, 3).
  - `long`: 1e5 steps of h = 0.1; the maximum relative energy error and the maximum `|p - ϑ(q)|`.
  - `poincare`: I1 over 1000 steps and I2 over t in [0, 20]. I1 uses 800 loop points, not the
    package default `NLOOP = 200`: with 200 points the Fourier quadrature limits the I1 error of the
    charged particle to 1e-6 to 1e-5 for every method, with 800 the projective methods and the
    2-stage Lobatto SPARK method in the singular gauge reach 1e-14 to 1e-13.
  - `convergence`: the error at t = 10 against an 8-stage Gauss reference of the ODE form at
    h = 1e-3, for h = 0.2 down to 0.0125; the order is the least-squares slope, which excludes
    errors below 1e-12.

  The projective VSPARK methods take the problem from `idaeproblem` (the full force
  f = ∇ϑᵀv - ∇H) and the non-projective SPARK methods from `idaeproblem_spark`. A projective method
  given `idaeproblem_spark` integrates other dynamics: on the Lotka-Volterra problems its solver
  fails within two steps, on the charged particle most runs finish with a wrong solution.
- **Coverage is uploaded to Codecov** from the `1` Linux job; there was no coverage before.
  `codecov.yml` sets the project and patch checks to a 1 % threshold.
- **Dependabot opens the `[compat]` bumps**, weekly, for the root `Project.toml` only, and ignores
  the standard libraries.
- **An advisory `Downgrade - ubuntu-latest` job tests the `[compat]` lower bounds.** It resolves
  each direct dependency of the root `Project.toml` to its lower bound on the lowest Julia and runs
  the suite there. It is not a required check.
- **`.gitignore` ignores the `figures/` and `symplecticity/` directories** at any depth. A driver
  run from the repository root writes its default output there, and no rule covered it.
- **`.gitignore` ignores `/runs` and `/results` at the root**, the default output directories of
  `scripts/paper.jl`.

### Changed

- **The Latexify bound rises to `"0.16.8"`** (from `"0.16"`). With the Julia floor at 1.13, the
  Downgrade job held Latexify at 0.16.0 and so resolved Unitful 1.24.0, which does not parse on
  Julia 1.13 (Aqua failed to precompile it). Unitful 1.25.1 is the first release that parses on
  Julia 1.13, and Latexify 0.16.8 is the first release that it admits.
- **The package runs on GeometricIntegrators 0.21 and GeometricIntegratorsBase 0.8.** The bounds
  in `Project.toml` rise to GeometricIntegrators `"0.21"`, GeometricIntegratorsBase `"0.8"`,
  PoincareInvariants `"0.5.3"` and Julia `"1.13"` (from `"0.20"`, `"0.7.2"`, `"0.5.1"` and
  `"1.12"`); GeometricProblems stays at `"0.10.4"`, and SimpleSolvers leaves `[deps]` and
  `[compat]` of `Project.toml` and `[deps]` of `test/Project.toml`. GeometricIntegratorsBase 0.8
  requires GeometricSolutions 0.7.4, and PoincareInvariants 0.5.3 is the first release that admits
  it. GeometricSolutions enters `[deps]` with the bound `"0.7.4"`, because `src/common.jl` imports
  its `ReturnCode`. The Julia floor is that of GeometricIntegrators 0.21 and
  GeometricIntegratorsBase 0.8, which require Julia 1.13. A caller on Julia 1.12 can no longer
  install this version, and the `min` job of CI runs Julia 1.13. The nonlinear solver is
  GeometricSolvers' `Newton` in place of SimpleSolvers', and a solve that does not converge stops
  at its `max_iterations = 100` or after `max_stalls = 2` in place of SimpleSolvers' stagnation
  test and the `f_stall_window = 50` of GeometricIntegratorsBase 0.7. A failed step is no longer a
  `NonlinearSolverException`: the run reports it in its `retcode`.
  `integrate_partial(idae, method; options...)` and
  `integrate_spark(idae, method; options...)` in `src/common.jl` now run GeometricIntegratorsBase's
  own run (`init` with `on_failure = :warn`, then `solve!`), and their `err` is `nothing` when the
  run's `retcode` is `Success`, the `retcode` when it is any other, and the caught exception when a
  step throws; `last_good` leaves out a copied state that holds a `NaN` in any of its variables.
  `integrate_spark` records the stage series through the run's `callback`. The keyword
  `verbosity`, which GeometricIntegratorsBase 0.8 refuses, and with it `SOLVER_VERBOSITY`, go;
  `quiet_solver_warnings!()` installs only the log filter, whose `QUIET_LOG_MODULES` gain
  `:GeometricIntegratorsBase`, and `scripts/paper.jl` calls it in place of setting
  `SOLVER_VERBOSITY`. The note on the solver now stands above `integrate_partial` and names no
  `f_stall_window`. A page line reads "Simulation crashed after N of M time steps: solver error –
  <retcode>." for a run that ends early with a failed solve, in place of SimpleSolvers' message or
  "NaNs detected in the solution", and a run that completes all M steps with failed solves gets the
  new line "Simulation completed all M time steps, but the nonlinear solver failed in K of them:
  <retcode>."; on SimpleSolvers such a run wrote no line. The `convergence` part of
  `scripts/paper.jl` reads `err === nothing`, so it now records such a run as an error of `NaN`
  and leaves it out of the fitted order, where SimpleSolvers counted it as a success.
  `test/integration/run_outcome.jl` tests the outcome of a run, the stage series, the page line and
  the log filter, in the `core` group. `test/tableau_lists.jl` moves from the `core` group to a new
  `slow` group, which the suite runs with `core` when it gets no test argument.
  The numbers of `scripts/guiding-center-4d-orders.jl` and `scripts/paper.jl` in the entries above
  and below were measured with SimpleSolvers as the nonlinear solver, last on GeometricIntegrators
  0.20 and SimpleSolvers 0.14, and are not re-measured on this stack.

  The pages were re-run on this stack (Documentation run 49081317194), and 84 outcome lines differ
  from those of the published pages (`gh-pages` `f4a19436`, built from `ed31bbd`). The cause of
  each is the change of stack above: GeometricSolvers' `Newton` with `max_iterations = 100` and
  `max_stalls = 2` in place of SimpleSolvers' solver, its stagnation test and
  `f_stall_window = 50`, and a failed step reported by the run's `retcode`. All 8 lines of the
  published pages change, each on a Lotka-Volterra page: the 6 crash lines of a run name the
  retcode `Unstable` as their cause, each after another number of steps, and the 2 lines of an
  ensemble show I₁ over another number of steps. 76 runs that complete all their steps get the new
  line on failed solves, where the published pages had none (—): 2 on the guiding-centre pages and
  74 on the massless charged particle pages. K6 records that their counts of failed solves differ
  from one page run to the next. Every figure of every page is regenerated, and the figures of a
  run whose line changed cover its new number of steps; the stage figures stay zero curves, as on
  the published pages (K3). The table lists each changed line; it compares the two stacks and ranks
  no method.

  | page | run | before | after |
  |:--|:--|:--|:--|
  | guiding-center-4d/guiding-center-4d-spark-lobspark | LobattoIIIABC(2) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | guiding-center-4d/guiding-center-4d-spark-lobspark | LobattoIIIABD(3) | — | Simulation completed all 10000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-glvprk | GLVPRK(2) | Simulation crashed after 25383 of 100000 time steps: NaNs detected in the solution. | Simulation crashed after 24465 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-plobatto1 | LobattoIIIAIIIB(2)pLobattoIIIAIIIB(2) | Simulation crashed after 40603 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 38539 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-plobatto2 | LobattoIIIAIIIB(2)pModifiedLobattoIIIAIIIB(2) | Simulation crashed after 40603 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 38539 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-pmidpoint | LobattoIIIAIIIB(2)pMidpoint | Simulation crashed after 276 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 273 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-pmidpoint | LobattoIIIAIIIB(2)pModifiedMidpoint | Simulation crashed after 276 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 273 of 100000 time steps: solver error – Unstable. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-pmidpoint | LobattoIIIAIIIB(2)pMidpoint (I₁) | I₁ shown over the first 230 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 175 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-pmidpoint | LobattoIIIAIIIB(2)pModifiedMidpoint (I₁) | I₁ shown over the first 230 of 1000 time steps: at least one member of the ensemble crashed. | I₁ shown over the first 175 of 1000 time steps: at least one member of the ensemble crashed. |
  | lotka-volterra-2d/lotka-volterra-2d-spark-psymmetric | LobattoIIIAIIIB(2)pSymmetric | Simulation crashed after 40546 of 100000 time steps: solver error – non-finite direction vector. | Simulation crashed after 38539 of 100000 time steps: solver error – Unstable. |
  | massless-charged-particle/massless-charged-particle-spark-glspark | GLRK(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-glspark | GLRK(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-glspark | GLRK(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-glvprk | GLVPRK(1) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-glvprk | GLVPRK(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-glvprk | GLVPRK(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-glvprk | GLVPRK(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-lobspark | LobattoIIIABC(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 17 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-lobspark | LobattoIIIABC(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 20 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-lobspark | LobattoIIIABD(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-lobspark | LobattoIIIABD(3) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-lobspark | LobattoIIIABD(4) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pinternal | GLRK(2)pInternal | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 19 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pinternal | GLRK(2)pModifiedInternal | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 23 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pinternal | GLRK(3)pInternal | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pinternal | GLRK(3)pModifiedInternal | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pinternal | GLRK(4)pInternal | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 47 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pinternal | GLRK(4)pModifiedInternal | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 33 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | GLRK(2)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 16 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | GLRK(2)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 13 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | GLRK(3)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | GLRK(3)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | GLRK(4)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 10 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | GLRK(4)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 10 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIAIIIB(3)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 21 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIAIIIB(3)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 15 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIAIIIB(4)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIAIIIB(4)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIAIIIB(5)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 8 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIAIIIB(5)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIBIIIA(3)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 16 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIBIIIA(3)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 10 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIBIIIA(4)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIBIIIA(4)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIBIIIA(5)pLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 12 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto1 | LobattoIIIBIIIA(5)pLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 9 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | GLRK(2)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 16 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | GLRK(2)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 13 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | GLRK(3)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | GLRK(3)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | GLRK(4)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 10 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | GLRK(4)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 10 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIAIIIB(3)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 15 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIAIIIB(3)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 21 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIAIIIB(4)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIAIIIB(4)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIAIIIB(5)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIAIIIB(5)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIBIIIA(3)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 6 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIBIIIA(3)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 10 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIBIIIA(4)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 9 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIBIIIA(4)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 8 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIBIIIA(5)pModifiedLobattoIIIAIIIB(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-plobatto2 | LobattoIIIBIIIA(5)pModifiedLobattoIIIBIIIA(2) | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | GLRK(2)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | GLRK(2)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | GLRK(3)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | GLRK(3)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | GLRK(4)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 9 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | GLRK(4)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 4 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIAIIIB(3)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIAIIIB(3)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIAIIIB(4)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIAIIIB(4)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIAIIIB(5)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIAIIIB(5)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIBIIIA(3)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 5 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIBIIIA(3)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 5 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIBIIIA(4)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIBIIIA(4)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 3 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIBIIIA(5)pMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 8 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-pmidpoint | LobattoIIIBIIIA(5)pModifiedMidpoint | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 8 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-psymmetric | GLRK(4)pSymmetric | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 2 of them: MaxIters. |
  | massless-charged-particle/massless-charged-particle-spark-psymmetric | LobattoIIIAIIIB(5)pSymmetric | — | Simulation completed all 100000 time steps, but the nonlinear solver failed in 1 of them: MaxIters. |

- **The pages are rendered by `docs/render_page.jl` in place of Weave.**
  `render_page(source, out_dir, mod)` runs each Julia chunk of a page in the problem module, with
  the page's output directory as the working directory, and writes what the chunk prints in its
  place. It refuses chunk options, a chunk opened by `~~~julia`, `` ```{julia} `` or
  `~~~{julia}`, inline code, a line that starts with `! `, a YAML header `---` on the first line,
  an unclosed chunk and a chunk with a value, and a chunk that throws stops the page. Weave cannot
  share an environment with GeometricSolvers, which GeometricIntegrators 0.21 requires, so it
  leaves `[deps]`. The 24 pages of the Documentation run 49024041372 on 718e18fd have the
  headings, bold paragraphs, links and images, in order, of the pages that Weave wrote for
  `ed31bbd` (`gh-pages` f4a19436), and every relative link and image target exists. The test of
  the driver compares a fixture page with Weave 0.10.12's output for it on Julia 1.13, with
  trailing spaces dropped and runs of blank lines collapsed; on another Julia it also drops each
  line that holds only `\`, the form in which Julia 1.15's Markdown prints a hard line break.
- **A CI test job saves the Julia cache only when it succeeds.**
- **`test/Project.toml` no longer repeats the root's `[compat]` bounds.** Its `GeometricIntegrators`
  and `GeometricProblems` entries are removed: a dependency of the root `Project.toml` takes its
  bound from the root only, so the test environment resolves exactly what users resolve.
- **The dependency bounds rise to GeometricIntegrators 0.20, GeometricIntegratorsBase 0.7.2,
  GeometricProblems 0.10.4, PoincareInvariants 0.5.1 and SimpleSolvers 0.14.1.** The floors of
  PoincareInvariants and SimpleSolvers are the releases that take GeometricBase 0.15, which
  declares its stubs public and requires Julia 1.11. GeometricIntegrators 0.20 and
  GeometricProblems 0.10.4 are the latest releases, and the floor of GeometricIntegratorsBase is the
  release that GeometricIntegrators 0.20 requires. Compat-only; nothing in `src/`, `test/`, `docs/`
  or `weave/` changes. The breaking change of GeometricIntegrators 0.19 and GeometricIntegratorsBase
  0.7, which the bounds keep, exchanges the symplectic Euler letters A and B, and no method used
  here is a symplectic Euler method. The breaking change of GeometricIntegrators 0.20 concerns the
  projection parameter R(∞) of the Runge-Kutta, partitioned Runge-Kutta and VPRK projections, none
  of which is used here. The breaking change of GeometricProblems 0.10 concerns `LinearWave` only,
  which is not used here. GeometricIntegratorsBase 0.7 still merges `f_stall_window = 50` from
  `default_options` into the options that `integrate_spark` passes, so the note above that function
  holds as written. The
  `Project.toml` comment on the three coupled releases names the coupling: GeometricIntegrators
  0.20 requires GeometricIntegratorsBase 0.7.2, and both require SimpleSolvers 0.14.1. The
  manifest resolves GeometricIntegrators 0.20.0 and RungeKutta 0.7.2; these are the versions that
  produce every number of `scripts/paper.jl`.
- **CI runs the shared workflow of the other experiment and package repositories.** The test matrix
  is Julia `min` (the `[compat] julia` floor) and `1` on Linux, macOS and Windows, with
  `pre` and `nightly` as advisory jobs. The pinned `1.10` gives way to `min`, and the job names
  change with it, so the required checks of branch protection can be one fixed list across all
  repositories. The test job's timeout is 120 minutes, where it was 60. A new
  `Doctests - ubuntu-latest` job skips itself here, because the repository has no
  `docs/Project.toml`.
- **Julia 1.12 becomes the floor** (`[compat] julia = "1.12"`, from 1.11). A caller on Julia 1.11
  can no longer install this version. Nothing in `src/` changes. The Aqua persistent-tasks check in
  `test/quality/aqua.jl` no longer raises `tmax` to 300 s. Aqua's `tmax` bounds only the exit of
  the precompilation process after the package has loaded, and on 1.12 that exit takes 0.7 to
  1.1 s, both warm and on a compiled cache that holds nothing (four runs, load average 17 to 44).
  The 25 to 28 s the check takes is the load before that exit, which no `tmax` covers.
- **The documentation workflow is `Documenter.yml`**, formerly `Documentation.yaml`. The rename
  leaves the weave pipeline as it is; only the action versions move to the current majors. The
  comment in `docs/Makefile` names the new file.

### Removed

- **Known issue K2**, the doubt that the `[sources]` entry in `test/Project.toml` works on
  Julia 1.10. CI run 36306710864 at `a16fc8d` answers it: the three Julia 1.10 jobs pass, on Linux,
  macOS and Windows.
