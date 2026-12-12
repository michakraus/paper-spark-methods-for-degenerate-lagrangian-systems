
include("../docs/render_page.jl")

include("../src/massless-charged-particle.jl")

for page in ("glvprk", "glspark", "lobspark", "pinternal", "pmidpoint", "psymmetric", "plobatto1", "plobatto2")
    render_page("weave/massless-charged-particle-spark-$(page).jmd",
        "build/massless-charged-particle-spark",
        MasslessChargedParticleSPARK)
end
