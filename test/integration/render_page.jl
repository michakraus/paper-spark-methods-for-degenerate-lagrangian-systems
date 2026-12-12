using Test

include(joinpath(@__DIR__, "..", "..", "docs", "render_page.jl"))

# The module of the fixture page: its chunks print Markdown as the `run_list` functions of a
# problem module do, and they resolve `fixture_run` here, not in `Main`.
module FixtureModule
using Markdown
using Markdown: MD, Paragraph, LineBreak
_linebreak(io) = show(io, "text/markdown", MD(Paragraph([LineBreak()])))
function fixture_run(k)
    show(stdout, "text/markdown", Markdown.parse("## Method $(k)"))
    _linebreak(stdout)
    show(stdout, "text/markdown", Markdown.parse("[Plots](method$(k).md)"))
    _linebreak(stdout)
    show(stdout, "text/markdown",
        Markdown.parse("**Simulation crashed after $(k) of 10 time steps: solver error – Unstable.**"))
    _linebreak(stdout)
    show(stdout, "text/markdown", Markdown.parse("![fixture](figures/method$(k).png)"))
    nothing
end
end

# The module that the edge pages run in.
module PageModule end

# Drops trailing spaces and collapses runs of blank lines, which Markdown reads alike.
normalise(s) = strip(replace(join(rstrip.(split(s, '\n')), '\n'), r"\n{3,}" => "\n\n"))

# The reference page `page.expected.md` is an output of Julia 1.13, whose Markdown standard library
# prints a hard line break, `LineBreak()`, as an empty line; Julia 1.15 prints it as a line that
# holds only `\`. On a Julia other than 1.13 the comparison drops such a line first.
hardbreaks(s) = VERSION.minor == 13 ? s : replace(s, r"^\\$"m => "")

# Writes `text` as `<dir>/page.jmd` and returns its path.
function page_source(dir, text)
    source = joinpath(dir, "page.jmd")
    write(source, text)
    return source
end

# The exception that `render_page` throws, or `nothing`.
function thrown(f)
    try
        f()
    catch err
        return err
    end
    return nothing
end

@testset "The fixture renders as page.expected.md" begin
    mktempdir() do dir
        out = joinpath(dir, "out")
        path = render_page(joinpath(@__DIR__, "..", "fixtures", "page.jmd"), out, FixtureModule)
        @test path == joinpath(out, "page.md")
        @test isfile(path)
        want = read(joinpath(@__DIR__, "..", "fixtures", "page.expected.md"), String)
        @test normalise(hardbreaks(read(path, String))) == normalise(want)
    end
end

@testset "A chunk runs in the output directory" begin
    chunk = "```julia\nwrite(\"written.txt\", \"x\"); nothing\n```\n"
    mktempdir() do dir
        caller = mkpath(joinpath(dir, "caller"))
        # `pwd()` returns the resolved path, and a temporary directory can lie below a
        # link, such as `/var` on macOS, so the directories are compared by `realpath`
        cd(caller) do
            source = page_source(dir, "# Page\n\n" * chunk)
            path = render_page(source, "out", PageModule)
            @test isfile(joinpath(caller, "out", "written.txt"))
            @test !isfile(joinpath(caller, "written.txt"))
            @test realpath(pwd()) == realpath(caller)
            @test isfile(joinpath(caller, path))

            rm(joinpath(caller, "out"); recursive = true)
            source = page_source(dir, "# Page\n\n" * chunk *
                                      "\n```julia\nerror(\"boom\")\n```\n")
            @test thrown(() -> render_page(source, "out", PageModule)) isa LoadError
            @test isfile(joinpath(caller, "out", "written.txt"))
            @test !isfile(joinpath(caller, "written.txt"))
            @test realpath(pwd()) == realpath(caller)
        end
    end
end

@testset "A chunk that throws stops the page" begin
    mktempdir() do dir
        source = page_source(dir, "# Page\n\n```julia\nnothing\nerror(\"boom\")\n```\n\nAfter.\n")
        out = joinpath(dir, "out")
        err = thrown(() -> render_page(source, out, PageModule))
        @test err isa LoadError
        @test err.file == "$(source):4"
        @test err.line == 2
        @test err.error isa ErrorException
        @test err.error.msg == "boom"
        @test !isfile(joinpath(out, "page.md"))
    end
end

@testset "A chunk with a value is refused" begin
    mktempdir() do dir
        source = page_source(dir, "# Page\n\n```julia\nx = 1 + 1\n```\n")
        out = joinpath(dir, "out")
        err = thrown(() -> render_page(source, out, PageModule))
        @test err isa ArgumentError
        @test startswith(err.msg, "$(source):3: the chunk returns a value")
        @test !isfile(joinpath(out, "page.md"))
    end
end

@testset "Chunk options are refused" begin
    for header in ("```julia; echo = true", "```julia{echo = true}")
        mktempdir() do dir
            source = page_source(dir, "# Page\n\n$(header)\nnothing\n```\n")
            err = thrown(() -> render_page(source, joinpath(dir, "out"), PageModule))
            @test err isa ArgumentError
            @test startswith(err.msg, "$(source):3: a chunk with options is not supported")
        end
    end
end

@testset "Inline code is refused" begin
    for line in ("Inline `j 2 + 3` here.", "Inline `julia 2 + 3` here.")
        mktempdir() do dir
            source = page_source(dir, "# Page\n\n$(line)\n")
            err = thrown(() -> render_page(source, joinpath(dir, "out"), PageModule))
            @test err isa ArgumentError
            @test startswith(err.msg, "$(source):3: inline code is not supported")
        end
    end
end

@testset "A chunk fence other than ```julia is refused" begin
    for header in ("~~~julia", "```{julia}", "~~~{julia}")
        mktempdir() do dir
            source = page_source(dir, "# Page\n\n$(header)\nnothing\n```\n")
            err = thrown(() -> render_page(source, joinpath(dir, "out"), PageModule))
            @test err isa ArgumentError
            @test startswith(err.msg,
                "$(source):3: only a \"```julia\" line opens a chunk")
        end
    end
end

@testset "A line of inline code is refused" begin
    mktempdir() do dir
        source = page_source(dir, "# Page\n\n! x = 2 + 3\n")
        err = thrown(() -> render_page(source, joinpath(dir, "out"), PageModule))
        @test err isa ArgumentError
        @test startswith(err.msg, "$(source):3: a line of inline code is not supported")
    end
end

@testset "A YAML header is refused" begin
    mktempdir() do dir
        source = page_source(dir, "---\ntitle: Page\n---\n\n# Page\n")
        err = thrown(() -> render_page(source, joinpath(dir, "out"), PageModule))
        @test err isa ArgumentError
        @test startswith(err.msg, "$(source):1: a YAML header is not supported")
    end
end

@testset "A ~~~julia, a ---, a ! and an image elsewhere in a page are copied" begin
    mktempdir() do dir
        text = "# Page\n\nA `~~~julia` fence. Look! A copied line.\n\n    ~~~julia\n\n---\n\n" *
               "![figure](figures/a.png)\n"
        source = page_source(dir, text)
        path = render_page(source, joinpath(dir, "out"), PageModule)
        @test readlines(path) == readlines(source)
    end
end

@testset "A chunk that is not closed is refused" begin
    mktempdir() do dir
        text = "# Page\n\n```julia\nnothing\n```\n\n```julia\nnothing\n"
        source = page_source(dir, text)
        err = thrown(() -> render_page(source, joinpath(dir, "out"), PageModule))
        @test err isa ArgumentError
        @test startswith(err.msg, "$(source):7: the chunk is not closed")
    end
end

@testset "A page without a chunk is copied" begin
    mktempdir() do dir
        text = "# Heading\n\nA paragraph with `code`.\n\n```math\nx = 1\n```\n\nThe end.\n"
        source = page_source(dir, text)
        out = joinpath(dir, "new", "out")
        @test !isdir(out)
        path = render_page(source, out, PageModule)
        @test isdir(out)
        @test readlines(path) == readlines(source)
    end
end

@testset "An empty chunk writes nothing" begin
    mktempdir() do dir
        source = page_source(dir, "Before.\n\n```julia\n```\n\nAfter.\n")
        path = render_page(source, joinpath(dir, "out"), PageModule)
        @test readlines(path) == ["Before.", "", "", "After."]
    end
end

@testset "Fences with trailing spaces open and close a chunk" begin
    mktempdir() do dir
        source = page_source(dir, "Before.\n\n```julia  \nprint(\"printed\")\n```  \n\nAfter.\n")
        path = render_page(source, joinpath(dir, "out"), PageModule)
        @test readlines(path) == ["Before.", "", "printed", "", "", "After."]
    end
end

@testset "A log message goes to the logger, not into the page" begin
    mktempdir() do dir
        source = page_source(dir, "```julia\n@info \"logged message\"\n```\n")
        path = @test_logs (:info, "logged message") render_page(
            source, joinpath(dir, "out"),
            PageModule)
        @test !occursin("logged message", read(path, String))
    end
end

@testset "A page of the same name is overwritten" begin
    mktempdir() do dir
        out = mkpath(joinpath(dir, "out"))
        write(joinpath(out, "page.md"), "old\n")
        source = page_source(dir, "new\n")
        path = render_page(source, out, PageModule)
        @test readlines(path) == ["new"]
    end
end
