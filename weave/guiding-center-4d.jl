include("../docs/render_page.jl")

include("../src/guiding-center-4d.jl")

for page in ("glvprk", "glspark", "lobspark", "pinternal", "pmidpoint", "psymmetric", "plobatto1", "plobatto2")
    render_page("weave/guiding-center-4d-spark-$(page).jmd",
        "build/guiding-center-4d-spark",
        GuidingCenter4dSPARK)
end
