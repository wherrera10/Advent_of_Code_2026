using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"


day08step(s, n) = s * reverse(s[n:(n+n-1)])

struct Day08Index
    states::Vector{Vector{Char}}
    stabilizedstep::Int
    stabilizedlength::Int
end

function Day08Index(seed::String)
    states = [collect(seed)]
    stabilizedstep = 0

    for step in 1:100
        prev = states[end]
        next = copy(prev)
        append!(next, reverse(@view prev[step:2step-1]))
        push!(states, next)

        if length(next) >= 2 * (step + 1)
            stabilizedstep = step
            break
        end
    end

    stabilizedstep > 0 || error("Failed to reach stabilization")

    return Day08Index(states, stabilizedstep, length(states[end]))
end

# Length of the generated string at a given step.
@inline function generation_length(idx::Day08Index, step::Int)::Int
    if step <= idx.stabilizedstep
        return length(idx.states[step + 1])
    end

    s = idx.stabilizedstep
    extra = (step * (step + 1) - s * (s + 1)) ÷ 2
    return idx.stabilizedlength + extra
end

# Find the generation step containing a position.
function find_generation(idx::Day08Index, pos::Int)
    pos > 0 || throw(ArgumentError("Position must be positive"))

    lo = 0
    hi = 1

    while generation_length(idx, hi) < pos
        hi *= 2
    end

    while lo < hi
        mid = lo + (hi - lo) ÷ 2

        if generation_length(idx, mid) < pos
            lo = mid + 1
        else
            hi = mid
        end
    end

    return lo
end

# Find a character using the precomputed index.
function char_at_position(idx::Day08Index, pos::Int)
    target_step = find_generation(idx, pos)

    # Position is within the precomputed states.
    if target_step <= idx.stabilizedstep
        return idx.states[target_step + 1][pos]
    end

    # Trace the position backwards.
    currentpos = pos
    currentstep = target_step

    while currentstep > idx.stabilizedstep
        prevlength = generation_length(idx, currentstep - 1)

        if currentpos > prevlength
            newpos = currentpos - prevlength

            # The appended segment is the reversed portion
            # of the preceding string.
            currentpos = 2 * currentstep - newpos
        end

        currentstep -= 1
    end

    return idx.states[idx.stabilizedstep + 1][currentpos]
end

# Convenience method for individual lookups.
# For multiple lookups, construct Day08Index only once.
function char_at_position(seed::String, pos::Int)
    return char_at_position(Day08Index(seed), pos)
end

function day08()
    part = ["", ""]
    lines = readlines(DATA_DIR * "day08.txt")

    seed = lines[1][(findlast(isspace, lines[1])+1):end]
    passstart = parse(Int, lines[2][(findlast(isspace, lines[2])+1):end])
    passlength = parse(Int, lines[3][(findlast(isspace, lines[3])+1):end])

    # Part 1: Direct generation.
    endpos = passstart + passlength - 1
    s = seed
    idx = 1

    while length(s) < endpos
        s = day08step(s, idx)
        idx += 1
    end

    part[1] = s[passstart:endpos]

    # Part 2: Precompute once, then perform fast lookups.
    bigstart = 100000000001404
    lookup = Day08Index(seed)

    password = Vector{Char}(undef, passlength)

    for i in 1:passlength
        password[i] = char_at_position(lookup, bigstart + i - 1)
    end

    part[2] = join(password)

    return part
end

@show day08()

@btime day08()
