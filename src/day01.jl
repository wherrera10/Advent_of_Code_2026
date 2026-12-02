using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

function day01()
    part = [0, 0]
    ids = [parse(Int, line) for line in filter(!isempty, split(read(DATA_DIR*"day01.txt", String), '\n'))]
    maxid = maximum(ids)
    counts = zeros(Int, maxid)
    for id in ids
        counts[id] += 1
    end
    pairs = sort!([(i, counts[i]) for i in 1:maxid if counts[i] > 0], by=x->x[2], rev=true)
    part[1] = prod([x[1] for x in pairs[1:3]])
    part[2] = prod([x[1] for x in pairs[end-2:end]])
    return part
end

@show day01() # [71020800, 31507434]

@btime day01()
