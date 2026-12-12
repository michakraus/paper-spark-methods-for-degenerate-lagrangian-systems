
include("../docs/render_page.jl")

include("../src/lotka-volterra-2d.jl")

for page in ("glvprk", "glspark", "lobspark", "pinternal", "pmidpoint", "psymmetric", "plobatto1", "plobatto2")
    render_page("weave/lotka-volterra-2d-spark-$(page).jmd",
        "build/lotka-volterra-2d-spark",
        LotkaVolterra2dSingularSPARK)
end
