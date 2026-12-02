using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

function countpathday02(program)
    colors = collect("roygbvroygbv")
    idx = 1
    distance = 0
    
    for ch in program
        newidx = findfirst(==(ch), @view colors[idx+1:end])
        distance += newidx
        idx = mod1(idx + newidx, 6)
    end
    
    return distance
end

function day02()
    part = [0, 0]
    part1program = filter(isletter, collect(read(DATA_DIR*"day02.txt", String)))
    part[1] = countpathday02(part1program)
    ordering = Dict(c => i for (i, c) in enumerate(collect("rvbgyo")))
    sortedprogram = sort(part1program, by = c -> ordering[c])
    part[2] = countpathday02(sortedprogram)
    return part # [3798, 6313]
end

@show day02() # [3798, 6313]

@btime day02()
