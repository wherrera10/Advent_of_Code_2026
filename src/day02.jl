using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

const DAY02_COLOR_CODES = collect("roygbvroygbv")
const DAY02_REORDERING = Dict(c => i for (i, c) in enumerate(collect("rvbgyo")))

function countpathday02(program)
    idx = 1
    distance = 0

    for ch in program
        newidx = findfirst(==(ch), @view DAY02_COLOR_CODES[idx+1:end])
        distance += newidx
        idx = mod1(idx + newidx, 6)
    end

    return distance
end
function day02()
    part = [0, 0]
    part1program = read(DATA_DIR*"day02.txt", String) |> strip |> collect
    part[1] = countpathday02(part1program)
    sortedprogram = sort(part1program, by = c -> DAY02_REORDERING[c])
    part[2] = countpathday02(sortedprogram)
    return part # [3798, 6313]
end


@show day02() # [3798, 6313]

@btime day02()
