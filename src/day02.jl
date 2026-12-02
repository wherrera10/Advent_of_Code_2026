using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

function countpathday02(pathstring)
    colors = collect("roygbvroygbv")
    idx = 1
    distance = 0
    for ch in pathstring
        newidx = findfirst(==(ch), @view colors[idx+1:end]) + 1
        newidx === nothing && throw(ErrorException("Character $ch not found"))
        distance += newidx - 1
        idx = mod1(idx + newidx - 1, 6)
    end
    return distance
end

function day02()
    part = [0, 0]

    pathstring = filter(isletter, collect(read(DATA_DIR*"day02.txt", String)))
    part[1] = countpathday02(pathstring)
    ordering = Dict(c => i for (i, c) in enumerate(collect("rvbgyo")))
    sortedprogram = sort(pathstring, by = c -> ordering[c])
    part[2] = countpathday02(sortedprogram)

    return part
end

@show day02() # [3798, 6313]

@btime day02()
