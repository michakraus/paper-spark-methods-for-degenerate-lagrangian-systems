using Weave

Weave.set_chunk_defaults!(:echo => false, :results => "raw")

include("../src/guiding-center-4d.jl")

for page in ("glvprk", "glspark", "lobspark", "pinternal", "pmidpoint", "psymmetric", "plobatto1", "plobatto2")
    weave("weave/guiding-center-4d-spark-$(page).jmd",
        out_path = "build/guiding-center-4d-spark",
        doctype = "github",
        mod = GuidingCenter4dSPARK)
end
