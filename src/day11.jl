using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"


# out-of-range default value for ranges
const MAX_VALUE = typemax(Int) - 1

""" Instruction struct for Day 11. Iff lo ≤ x ≤ hi, x is mapped to s * x + c (s = ±1) """
struct Day11Instruction
    s::Int # sign (±1)
    c::Int
    lo::Int
    hi::Int
end

""" Sort ranges and merge overlapping or adjacent ones in place. """
@inline function day11mergeranges!(ranges)
    isempty(ranges) && return ranges
    sort!(ranges; by = first)
    n = 1
    for k in 2:length(ranges)
        r = ranges[k]
        if r.start <= ranges[n].stop + 1
            ranges[n] = ranges[n].start:max(ranges[n].stop, r.stop)
        else
            ranges[n += 1] = r
        end
    end
    return resize!(ranges, n)
end

function day11()
    part = [0, 0]
    instructions = Day11Instruction[]

    for line in readlines(DATA_DIR * "day11.txt")
        t = split(line)
        add = t[4] == "+"
        c = parse(Int, t[add ? 5 : 3])
        lo, hi = -MAX_VALUE, MAX_VALUE
        if length(t) > 5
            j = parse(Int, t[end])
            t[end-1] == "<" && (hi = j - 1)
            t[end-1] == ">" && (lo = j + 1)
        end
        push!(instructions, Day11Instruction(add ? 1 : -1, c, lo, hi))
    end

    target = 2026
    acc = target

    for (; s, c, lo, hi) in instructions
        lo <= acc <= hi && (acc = s * acc + c)
    end

    part[1] = acc

    current, next = [target:target], UnitRange{Int}[]

    for instr in Iterators.reverse(instructions)
        empty!(next)
        for r in current
            a, b = r.start, r.stop
            x, y = minmax(instr.s * (a - instr.c), instr.s * (b - instr.c))
            for piece in (max(x, instr.lo):min(y, instr.hi), # instruction to be conditionally applied
                a:min(b, instr.lo-1), # skipped if below condition
                max(a, instr.hi+1):b) # skipped if above condition
                isempty(piece) || push!(next, piece)
            end
        end
        day11mergeranges!(next)
        current, next = next, current
    end

    part[2] = sum(length, current; init = 0)
    return part
end

@show day11()

@btime day11()
