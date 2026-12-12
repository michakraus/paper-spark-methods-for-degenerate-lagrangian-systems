#
# The page driver: runs the Julia chunks of one `.jmd` page and writes its Markdown in the form of
# the chunk settings `:echo => false, :results => "raw"` and doctype "github": each chunk is
# replaced by what it prints, and every other line is copied.
#
# A page holds only what this driver supports, and anything else stops it with an error that
# names the page and the line: a chunk opens with a bare "```julia" line, not "~~~julia",
# "```{julia}" or "~~~{julia}", closes with "```", has no options, and returns `nothing`; no
# line holds inline code (`j …` or `julia …`) or starts with "!" and a space, and the first line
# is no YAML header "---".
#

"""
    render_page(source, out_dir, mod)

Render the page `source` into `<out_dir>/<stem of source>.md` and return that path.

Each chunk runs in the module `mod`, with `out_dir` as the working directory, so that the
figures and plot pages it writes land beside the page; the caller's directory is restored
afterwards, also after an exception. What a chunk prints to `stdout` replaces the chunk in the
page. A chunk's exception propagates as the `LoadError` of `include_string`, whose file is
`"<source>:<n>"`, with `n` the page line of the chunk's first code line. The page is written
only after its last chunk has run, so a page that fails leaves no page file.
"""
function render_page(source::AbstractString, out_dir::AbstractString, mod::Module)
    mkpath(out_dir)
    path = joinpath(out_dir, splitext(basename(source))[1] * ".md")
    lines = readlines(source)
    page = IOBuffer()
    i = 1
    while i <= length(lines)
        line = lines[i]
        i == 1 && rstrip(line) == "---" &&
            throw(ArgumentError("$(source):$(i): a YAML header is not supported"))
        occursin(r"^(~~~\{?|```\{)julia", line) &&
            throw(ArgumentError("$(source):$(i): only a \"```julia\" line opens a chunk"))
        if startswith(line, "```julia")
            rstrip(line) == "```julia" ||
                throw(ArgumentError("$(source):$(i): a chunk with options is not supported"))
            j = findnext(l -> rstrip(l) == "```", lines, i + 1)
            j === nothing && throw(ArgumentError("$(source):$(i): the chunk is not closed"))
            output = run_chunk(source, i, join(lines[(i + 1):(j - 1)], '\n'), out_dir, mod)
            isempty(output) || println(page, output, '\n')
            i = j + 1
        else
            occursin(r"`j(ulia)? ", line) &&
                throw(ArgumentError("$(source):$(i): inline code is not supported"))
            occursin(r"^!\s", line) &&
                throw(ArgumentError("$(source):$(i): a line of inline code is not supported"))
            println(page, line)
            i += 1
        end
    end
    write(path, take!(page))
    return path
end

# Runs the chunk that opens on line `i` of `source` and returns what it prints. `stdout` goes to a
# temporary file, since `redirect_stdout` takes no `IOBuffer`.
function run_chunk(source, i, code, out_dir, mod)
    mktemp() do tmp, io
        value = cd(out_dir) do
            redirect_stdout(io) do
                Base.include_string(mod, code, "$(source):$(i + 1)")
            end
        end
        value === nothing || throw(ArgumentError(
            "$(source):$(i): the chunk returns a value, which the page does not show"))
        close(io)
        read(tmp, String)
    end
end
