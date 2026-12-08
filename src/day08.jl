using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

function day08findchar(seed::AbstractString, pos::Integer)::Char
    while pos > length(seed)
        prefixlen = pos - length(seed)
        n = isqrt(prefixlen * 2)
        if n * (1 + n) ÷ 2 < prefixlen
            n += 1
        end
        start = n * (n - 1) ÷ 2 + 1 # triangular number formula, + 1 for 1-based indexing
        iterpos = prefixlen - start
        pos = 2 * (n - 1) - iterpos + 1
    end

    return seed[pos]
end

function day08()
    part = ["", ""]
    lines = readlines(DATA_DIR * "day08.txt")

    seed = lines[1][(findlast(isspace, lines[1])+1):end]
    passstart = parse(Int, lines[2][(findlast(isspace, lines[2])+1):end])
    passlength = parse(Int, lines[3][(findlast(isspace, lines[3])+1):end])

    part[1] = prod(day08findchar(seed, i) for i in passstart:passstart+passlength-1)

    bigstart = passstart + 100000000000000
    part[2] = prod(day08findchar(seed, i) for i in bigstart:bigstart+passlength-1)

    return part
end

@show day08()

@btime day08()
