using Documenter
using GeometricIntegrators
using GeometricIntegrators.SPARK

makedocs(;
    authors = "Michael Kraus",
    sitename = "SPARK Methods for Degenerate Lagrangian Systems",
    # Keep broken references in the generated material non-fatal (Documenter ≥ 1 errors on
    # them by default): the pages under `docs/src/<problem>/` are written by `run_list`, and
    # a build in which some integrators crashed should still yield a site to look at.
    warnonly = [:cross_references],
    format = Documenter.HTML(;
        prettyurls = get(ENV, "CI", "false") == "true",
        canonical = "https://michakraus.github.io/paper-spark-methods-for-degenerate-lagrangian-systems",
        assets = String[]
    ),
    pages = [
        "Home" => "index.md",
        "Integrators" => "integrators.md",
        "Tableaus" => "tableaus.md",
        "Lotka-Volterra 2d" => [
            "Gauss-Legendre VPRK Methods" => "lotka-volterra-2d/lotka-volterra-2d-spark-glvprk.md",
            "Gauss-Legendre SPARK Methods" => "lotka-volterra-2d/lotka-volterra-2d-spark-glspark.md",
            "Gauss-Lobatto SPARK Methods" => "lotka-volterra-2d/lotka-volterra-2d-spark-lobspark.md",
            "Internal Stage Projection" => "lotka-volterra-2d/lotka-volterra-2d-spark-pinternal.md",
            "Lobatto Projections • Definition 1" => "lotka-volterra-2d/lotka-volterra-2d-spark-plobatto1.md",
            "Lobatto Projections • Definition 2" => "lotka-volterra-2d/lotka-volterra-2d-spark-plobatto2.md",
            "Midpoint Projection" => "lotka-volterra-2d/lotka-volterra-2d-spark-pmidpoint.md",
            "Symmetric Projection" => "lotka-volterra-2d/lotka-volterra-2d-spark-psymmetric.md"
        ],
        "Massless Charged Particle" => [
            "Gauss-Legendre VPRK Methods" => "massless-charged-particle/massless-charged-particle-spark-glvprk.md",
            "Gauss-Legendre SPARK Methods" => "massless-charged-particle/massless-charged-particle-spark-glspark.md",
            "Gauss-Lobatto SPARK Methods" => "massless-charged-particle/massless-charged-particle-spark-lobspark.md",
            "Internal Stage Projection" => "massless-charged-particle/massless-charged-particle-spark-pinternal.md",
            "Lobatto Projections • Definition 1" => "massless-charged-particle/massless-charged-particle-spark-plobatto1.md",
            "Lobatto Projections • Definition 2" => "massless-charged-particle/massless-charged-particle-spark-plobatto2.md",
            "Midpoint Projection" => "massless-charged-particle/massless-charged-particle-spark-pmidpoint.md",
            "Symmetric Projection" => "massless-charged-particle/massless-charged-particle-spark-psymmetric.md"
        ],
        "Guiding-Centre Dynamics in 4d" => [
            "Gauss-Legendre VPRK Methods" => "guiding-center-4d/guiding-center-4d-spark-glvprk.md",
            "Gauss-Legendre SPARK Methods" => "guiding-center-4d/guiding-center-4d-spark-glspark.md",
            "Gauss-Lobatto SPARK Methods" => "guiding-center-4d/guiding-center-4d-spark-lobspark.md",
            "Internal Stage Projection" => "guiding-center-4d/guiding-center-4d-spark-pinternal.md",
            "Lobatto Projections • Definition 1" => "guiding-center-4d/guiding-center-4d-spark-plobatto1.md",
            "Lobatto Projections • Definition 2" => "guiding-center-4d/guiding-center-4d-spark-plobatto2.md",
            "Midpoint Projection" => "guiding-center-4d/guiding-center-4d-spark-pmidpoint.md",
            "Symmetric Projection" => "guiding-center-4d/guiding-center-4d-spark-psymmetric.md"
        ]
    ]
)

# Skipped when the weave matrix of the CI workflow did not complete (`DEPLOY_DOCS` is set
# there): publishing a site that is missing the pages of the failed jobs would silently
# drop results from the documentation. Defaults to deploying, so that local builds and
# manual runs are unaffected.
if get(ENV, "DEPLOY_DOCS", "true") == "true"
    deploydocs(;
        repo = "github.com/michakraus/paper-spark-methods-for-degenerate-lagrangian-systems",
        devbranch = "main"
    )
else
    @warn "Incomplete weave run – skipping deploydocs. The built site is kept as a CI artifact."
end
