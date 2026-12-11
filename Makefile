
all: lv2d mcp gc4d

lv2d:
	julia --color=yes --project weave/lotka-volterra-2d.jl

mcp:
	julia --color=yes --project weave/massless-charged-particle.jl

gc4d:
	julia --color=yes --project weave/guiding-center-4d.jl

clean:
	rm -Rf build
