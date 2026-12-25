using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

const UP    = 0x01
const DOWN  = 0x02
const LEFT  = 0x04
const RIGHT = 0x08
const DOT  = UInt8('.')
const WALL = UInt8('#')   # padding around the grid
const PIPES = (
    UInt8('|') => UP   | DOWN,
    UInt8('-') => LEFT | RIGHT,
    UInt8('L') => UP   | RIGHT,
    UInt8('J') => UP   | LEFT,
    UInt8('7') => DOWN | LEFT,
    UInt8('F') => DOWN | RIGHT,
)
const CONN = let t = zeros(UInt8, 256)
    for (ch, m) in PIPES
        t[Int(ch) + 1] = m
    end
    t
end
const PIPE_OF = let t = zeros(UInt8, 16)
    for (ch, m) in PIPES
        t[Int(m) + 1] = ch
    end
    t
end
const MULT = let t = zeros(Int, 256)
    for (ch, m) in zip("|-F7LJ", (2, 3, 5, 7, 11, 13))
        t[Int(ch) + 1] = m
    end
    t
end

@inline day09opposite(m::UInt8) = ((m & 0x05) << 1) | ((m & 0x0a) >> 1)
@inline day09offset(d::UInt8, R::Int) = d == UP ? -1 : d == DOWN ? 1 : d == LEFT ? -R : R

@inline function day09neighbormasks(g::Matrix{UInt8}, i::Int, R::Int)
    open_m = 0x00
    wall_m = 0x00
    for (d, off) in ((UP, -1), (DOWN, 1), (LEFT, -R), (RIGHT, R))
        nb = g[i + off]
        nb == DOT && continue
        if (CONN[nb + 1] & day09opposite(d)) != 0
            open_m |= d
        else
            wall_m |= d
        end
    end
    return open_m, wall_m
end

@inline function day09localrule(open_m::UInt8, wall_m::UInt8)
    count_ones(open_m) == 2 && return open_m
    count_ones(wall_m) == 2 && return 0x0f ⊻ wall_m
    return 0x00
end

function day09traceend(g::Matrix{UInt8}, i::Int, d::UInt8, R::Int)
    cur = i + day09offset(d, R)
    while true
        m = CONN[g[cur] + 1]
        m == 0 && return cur
        d = m & ~day09opposite(d)
        cur += day09offset(d, R)
    end
end

function day09rule3mask(g::Matrix{UInt8}, i::Int, open_m::UInt8, wall_m::UInt8, R::Int)
    (count_ones(open_m) == 1 && count_ones(wall_m) == 1) || return 0x00
    free = 0x0f ⊻ open_m ⊻ wall_m
    c1 = free & -free
    c2 = free ⊻ c1
    other = day09traceend(g, i, open_m, R)
    other == i + day09offset(c1, R) && return open_m | c2
    other == i + day09offset(c2, R) && return open_m | c1
    return 0x00
end

@inline function day09pushunknownneighbors!(stack::Vector{Int}, g::Matrix{UInt8}, i::Int, R::Int)
    for off in (-1, 1, -R, R)
        g[i + off] == DOT && push!(stack, i + off)
    end
end

function day09propagate!(g::Matrix{UInt8}, stack::Vector{Int}, R::Int)
    while !isempty(stack)
        i = pop!(stack)
        g[i] == DOT || continue
        open_m, wall_m = day09neighbormasks(g, i, R)
        mask = day09localrule(open_m, wall_m)
        mask == 0 && continue
        g[i] = PIPE_OF[mask + 1]
        day09pushunknownneighbors!(stack, g, i, R)
    end
end

function day09filljunctions!(g::Matrix{UInt8}, use_rule3::Bool = false)
    R, C = size(g)
    remaining = [r + (c - 1) * R for c in 2:C-1 for r in 2:R-1 if g[r, c] == DOT]
    stack = copy(remaining)
    day09propagate!(g, stack, R)

    if use_rule3
        changed = true

        while changed
            changed = false
            filter!(i -> g[i] == DOT, remaining)
            for i in remaining
                g[i] == DOT || continue
                open_m, wall_m = day09neighbormasks(g, i, R)
                mask = day09rule3mask(g, i, open_m, wall_m, R)
                mask == 0 && continue
                g[i] = PIPE_OF[mask + 1]
                day09pushunknownneighbors!(stack, g, i, R)
                changed = true
            end
            day09propagate!(g, stack, R)
        end

    end
    return g
end

function day09checksum(g::Matrix{UInt8})
    R, C = size(g)
    res = 0
    for c in 2:C-1, r in 2:R-1
        m = MULT[g[r, c] + 1]
        m == 0 && continue
        res += (1000 * (c - 2) + (r - 2) + 1) * m   # 0-based (r, c)
    end
    return res
end

function day09()
	part = [0, 0]
    lines = readlines(DATA_DIR * "day09.txt")
    rows  = length(lines)
    cols  = maximum(ncodeunits, lines)
    g = fill(WALL, rows + 2, cols + 2)
    for (r, line) in enumerate(lines), (c, b) in enumerate(codeunits(line))
        g[r + 1, c + 1] = b
    end
    part[1] = day09checksum(day09filljunctions!(copy(g), false))
    part[2] = day09checksum(day09filljunctions!(copy(g), true))
    return part
end

@show day09()

@btime day09()
