using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

""" Take first 3 chars starting at index i, return number from 0 to 999 """
@inline day01d3parse(s, i) = (s[i] - '0') * 100 + (s[i+1] - '0') * 10 + (s[i+2] - '0')

function day01()
    part = [0, 0]
    numbers = strip(read(DATA_DIR*"day01.txt", String))
    counts = zeros(Int, 1000)
    for i in 1:4:length(numbers)-2
        counts[day01d3parse(numbers, i)] += 1
    end
    pairs = sort!([p for p in enumerate(counts) if p[2] > 0], by = p -> p[2], rev=true)
    part[1] = prod([x[1] for x in pairs[1:3]])
    part[2] = prod([x[1] for x in pairs[end-2:end]])
    return part # [71020800, 31507434]
end

@show day01()

@btime day01()
