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
- **The dependency bounds are GeometricIntegrators 0.20, GeometricIntegratorsBase 0.7.2,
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
- **The Weave floor is `"0.10.11"`**, in `Project.toml`: up to 0.10.10 Weave caps Highlights at 0.4,
  and so DocStringExtensions at 0.8, while GeometricProblems 0.9.1 needs DocStringExtensions 0.9
  through EulerLagrange 0.5.2 and Symbolics 7, so the floors do not resolve together. Compat-only;
  no behaviour changes.
- **CI runs the shared workflow of the other experiment and package repositories.** The test matrix
  is Julia `min` (the `[compat] julia` floor, 1.12) and `1` on Linux, macOS and Windows, with
  `pre` and `nightly` as advisory jobs. The pinned `1.10` gives way to `min`, and the job names
  change with it, so the required checks of branch protection can be one fixed list across all
  repositories. The test job's timeout is 120 minutes, where it was 60. A new
  `Doctests - ubuntu-latest` job skips itself here, because the repository has no
  `docs/Project.toml`.
- **Julia 1.12 is the floor** (`[compat] julia = "1.12"`, from 1.11). A caller on Julia 1.11 can
  no longer install this version. Nothing in `src/` changes. The Aqua persistent-tasks check in
  `test/quality/aqua.jl` no longer raises `tmax` to 300 s. Aqua's `tmax` bounds only the exit of
  the precompilation process after the package has loaded, and on 1.12 that exit takes 0.7 to
  1.1 s, both warm and on a compiled cache that holds nothing (four runs, load average 17 to 44).
  The 25 to 28 s the check takes is the load before that exit, which no `tmax` covers.
- **The documentation workflow is `Documenter.yml`**, formerly `Documentation.yaml`. The weave
  pipeline is unchanged; only the action versions move to the current majors. The comment in
  `docs/Makefile` names the new file.

### Removed

- **Known issue K2**, the doubt that the `[sources]` entry in `test/Project.toml` works on
  Julia 1.10. CI run 36306710864 at `a16fc8d` answers it: the three Julia 1.10 jobs pass, on Linux,
  macOS and Windows.
