"""
 Day     Seconds
=================
day01   3.09e-5
day02   2.58e-5
day03   0.0010121
day04   0.0006934
day05   0.0005679
day06   0.0005386
day07   0.0006149
day08   2.6e-5
day09   0.0012323
day10   0.0076136
day11   0.0036348
day12   0.0064295
=================
Total   0.0224198
"""

using Test, BenchmarkTools, OffsetArrays, SparseArrays

const DATA_DIR = "~/aoc_2026/data/"

""" Take first 3 chars starting at index i, return number from 0 to 999 """
@inline day01d3parse(s, i) = (s[i] - '0') * 100 + (s[i+1] - '0') * 10 + (s[i+2] - '0')

function day01()
    part = [0, 0]
    numbers = strip(read(DATA_DIR*"day01.txt", String))
    counts = zeros(Int, 1000)

    for i in 1:4:(length(numbers)-2)
        counts[day01d3parse(numbers, i)] += 1
    end

    pairs = sort!([p for p in enumerate(counts) if p[2] > 0], by = p -> p[2])
    part[1] = prod([x[1] for x in pairs[(end-2):end]])
    part[2] = prod([x[1] for x in pairs[1:3]])
    return part # [71020800, 31507434]
end

@test day01() == [71020800, 31507434]


function day02()
    part = [0, 0]
    colorcodes = collect("roygbvroygbv")
    program = strip(read(DATA_DIR*"day02.txt", String))
    nr, no, ny, ng, nb, nv = 0, 0, 0, 0, 0, 0
    idx = 1
    part[1] = 0

    for ch in program
        if ch == 'r'
            nr += 1
        elseif ch == 'o'
            no += 1
        elseif ch == 'y'
            ny += 1
        elseif ch == 'g'
            ng += 1
        elseif ch == 'b'
            nb += 1
        elseif ch == 'v'
            nv += 1
        end
        newidx = findfirst(==(ch), @view colorcodes[(idx+1):end])
        part[1] += newidx
        idx = mod1(idx + newidx, 6)
    end

    part[2] = 6(nr + no + ny + ng + nb + nv) - something(findlast(!iszero, [nv, nb, ng, ny, no]), 0)
    return part # [3798, 6313]
end

@test day02() == [3798, 6313]

function day03()
    part = [0, 0]
    forestmap = map(x -> x == '#', stack(readlines(DATA_DIR*"day03.txt"), dims = 1))
    nrows, ncols = size(forestmap)
    # just look at the trees, don't bother with empty spaces
    trees = [(r, c) for r in 1:nrows for c in 1:ncols if forestmap[r, c]]

    for (k, tree) in enumerate(trees)
        r, c = tree
        # Skip if the current tree is on the last row or column
        r == nrows && continue
        c == ncols && continue
        for l in (k+1):length(trees)
            r2, c2 = trees[l] # this is the next tree to compare with the current one
            r2 == nrows && break
            dr, dc = r2 - r, c2 - c
            if dc > 0 && dr < c && r2 + dc <= nrows &&
               forestmap[r+dc, c-dr] && forestmap[r2+dc, c2-dr]
                part[1] += dr == 0 # only if r == r2 (same row)
                part[2] += 1
            end
        end
    end

    return part # [290, 1115]
end

@test day03() == [290, 1115]


""" Find the shortest repeating instructions that can generate input sequence """
function day04shortestsequence(input::AbstractString)
    seq = collect(input)
    seqlength = length(seq)
    instructions = Char[]

    all(==('?'), seq) && return 1 # if all characters '?' then shortest sequence is 1

    for len in 1:(seqlength-1)
        empty!(instructions) # re-use instructions memory within loop
        append!(instructions, @view seq[1:len])
        found = true

        for i in 1:(seqlength-len)
            instructionchar = seq[len+i] # start with second char looking for duplicates
            pos = mod1(i, len) # cycle instructions characters starting with first char
            barcodechar = instructions[pos]

            if instructionchar == '?'
                continue
            elseif barcodechar == '?'
                instructions[pos] = instructionchar # successfully found first option to fill
            elseif instructionchar != barcodechar # match failed at position pos
                found = false
                break
            end
        end

        found && return len
    end

    return seqlength # default to the full length if no shorter instructions is found
end
function day04()
    part = [0, 0]
    inputtext = read(DATA_DIR*"day04.txt", String) |> strip
    barcodes = split(inputtext, "\n")
    bigbarcode = replace(inputtext, r"\s" => "")
    part[1] = sum(day04shortestsequence(seq) for seq in barcodes)
    part[2] = day04shortestsequence(bigbarcode)
    return part # [7874, 1772]
end

@test day04() == [7874, 1772]


function day05()
    part = [0, 0]
    matchdigits, replacedigits, divs, muls, appends = Int[], Int[], Int[], Int[], Int[]
    octs, bksp = false, false

    buttontexts = split(read(DATA_DIR*"day05.txt", String), r"[\s\[\]]+", keepempty = false)

    for s in buttontexts
        if contains(s, "->")
            d1, d2 = parse(Int, s[1:1]), parse(Int, s[4:end]) # assumes the format is "x->y"
            push!(matchdigits, d1)
            push!(replacedigits, d2)
        elseif s[1] == '/'
            push!(divs, parse(Int, s[2:end]))
        elseif s[1] == '*'
            push!(muls, parse(Int, s[2:end]))
        elseif s == "oct"
            octs = true
        elseif s == "bksp"
            bksp = true
        else
            k = parse(Int, s)
            push!(appends, k)
        end
    end

    foundvalues = OffsetArray(zeros(Bool, 10000), 0:9999) # indexed by value: which values are present
    foundvalues[0] = true # initial value 0 is present
    workingvalues = copy(foundvalues) # array to track values being worked on
    newvalues = OffsetArray(zeros(Bool, 10000), 0:9999)
    numcount = 1
    digbuf = zeros(Int, 5)

    for press in 1:100
        newvalues .= false
        for val in eachindex(workingvalues)
            !workingvalues[val] && continue
            for (m, r) in zip(matchdigits, replacedigits)
                digits!(digbuf, val)
                d = @view digbuf[1:(val>999 ? 4 : val>99 ? 3 : val>9 ? 2 : 1)]
                n = evalpoly(10, replace(d, m => r))
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            for d in divs
                n = val ÷ d
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            for m in muls
                n = val * m
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            for a in appends
                n = 10 * val + a
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            if octs
                n = evalpoly(10, digits!(digbuf, val, base = 8))
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            if bksp
                n = val ÷ 10
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
        end

        foundvalues .|= newvalues
        if press == 3
            part[1] = sum(v for v in 0:999 if foundvalues[v])
        end
        newcount = count(foundvalues)
        if newcount == numcount
            part[2] = sum(v for v in eachindex(foundvalues) if foundvalues[v])
            break
        end
        numcount = newcount
        workingvalues .= newvalues
    end

    return part # [21665, 40020712]
end

@test day05() == [21665, 40020712]

function day06()
    part = [0, 0, 0]
    nodenumbers = [parse.(Int, split(line, r"[\-,]+", keepempty = false))
                   for line in readlines(DATA_DIR * "day06.txt")]
    maxid = maximum(maximum, nodenumbers)

    # create the adjacency list for graph
    adj = [Int[] for _ in 1:maxid]
    deg = zeros(Int, maxid)

    for nodes in nodenumbers
        u = nodes[1]
        for v in @view nodes[2:end]
            push!(adj[u], v)
            push!(adj[v], u)
            deg[u] += 1
            deg[v] += 1
        end
    end

    nactive = count(>(0), deg) # number of connected vertices
    sidelength = isqrt(nactive)

    # find the grid's four corners (degree 2)
    corners = findall(==(2), deg)

    """ BFS to find all distances from a corner to all vertices """
    function bfs(src)
        dist = fill(typemax(Int), maxid) # inacessible vertices have distance typemax(Int)
        dist[src] = 0
        q = [src]
        for u in q
            for v in adj[u]
                if dist[v] == typemax(Int)
                    dist[v] = dist[u] + 1
                    push!(q, v)
                end
            end
        end
        return dist
    end

    d1 = bfs(corners[1])
    adjacentcorner = corners[findfirst(v -> d1[v] == sidelength - 1, corners)]
    d2 = bfs(adjacentcorner)

    """ Get grid's (x, y) for vertex v from distances to corners using trilateration """
    @inline function pos(v)
        x = (d1[v] - d2[v] + sidelength - 1) ÷ 2
        return (x, d1[v] - x)
    end

    # Part 1 – find the center of the grid
    mid = sidelength ÷ 2
    for v in 1:maxid
        if deg[v] > 0 && pos(v) == (mid, mid)
            part[1] = v
            break
        end
    end

    # Part 2 – orient coordinate system using the three pinned lights then find vertex 2026
    pin1, pin2, pin3 = (1, 47, 30), (2, 29, 59), (3, 56, 35)

    for mirrordiagonal in (false, true), mirrorxaxis in (-1, 1), mirroryaxis in (-1, 1)
        @inline transform(p) =
            mirrordiagonal ? (mirrorxaxis * p[2], mirroryaxis * p[1]) :
            (mirrorxaxis * p[1], mirroryaxis * p[2])

        t1 = transform(pos(pin1[1]))
        t2 = transform(pos(pin2[1]))
        t3 = transform(pos(pin3[1]))

        dx = pin1[2] - t1[1]
        dy = pin1[3] - t1[2]

        if t2[1] + dx == pin2[2] && t2[2] + dy == pin2[3] &&
           t3[1] + dx == pin3[2] && t3[2] + dy == pin3[3]
            t2026 = transform(pos(2026))
            part[2] = t2026[1] + dx
            part[3] = t2026[2] + dy
            break
        end
    end

    return part # [1625, 27, 54]
end

@test day06() == [1625, 27, 54]

const XY = Tuple{Int, Int}
function day07()
    inputtext = readlines(DATA_DIR * "day07.txt")
    locations = Vector{Tuple{String, XY}}()
    deltas = Vector{Tuple{String, String, XY}}()
    orderings = Vector{Tuple{String, String, String}}()
    allnames = Set{String}()

    for instruction in inputtext
        if contains(instruction, "from")
            arr = split(instruction, r"\s|,", keepempty = false)
            n1, n2 = arr[1], arr[end]
            x, y = parse(Int, arr[3]), parse(Int, arr[4])
            push!(deltas, (n1, n2, (x, y)))
            push!(allnames, n1, n2)
        elseif contains(instruction, "between")
            arr = split(instruction, r"\s|,", keepempty = false)
            n1, n2, n3 = arr[1], arr[4], arr[end]
            push!(orderings, (n1, n2, n3))
            push!(allnames, n1, n2, n3)
        elseif contains(instruction, "at")
            arr = split(instruction, r"\s|,", keepempty = false)
            n1 = arr[1]
            x, y = parse(Int, arr[4]), parse(Int, arr[end])
            push!(locations, (n1, (x, y)))
            push!(allnames, n1)
        else
            error("Unknown instruction: $instruction")
        end
    end

    # Every constraint is a linear equation in the unknown points, so solve all together.
    index = Dict(name => i for (i, name) in enumerate(allnames))
    rows, cols, coefficients = Int[], Int[], Float64[]
    rhs = XY[]

    """ Add the equation: sum of coefficient * point[name] == value """
    function addequation!(value, terms...)
        push!(rhs, value)
        for (name, coefficient) in terms
            push!(rows, length(rhs))
            push!(cols, index[name])
            push!(coefficients, coefficient)
        end
    end

    for (name, point) in locations
        addequation!(point, name => 1)
    end
    for (location, ref_location, offset) in deltas
        addequation!(offset, location => 1, ref_location => -1)
    end
    for (midpoint, loc1, loc2) in orderings
        addequation!((0, 0), midpoint => 2, loc1 => -1, loc2 => -1)
    end

    A = sparse(rows, cols, coefficients, length(rhs), length(index))
    coords = A \ [p[k] for p in rhs, k in 1:2] # \ to solve matrix equation for coordinates

    part = [Tuple(round.(Int, coords[index[name], :])) for name in ("SHOVEL", "X")]

    return part # [(17517, 15487), (15699, 13150)]
end

@test day07() == [(17517, 15487), (15699, 13150)]

""" Day 08 find character function for triangular sequence based password generation """
function day08findchar(seed::AbstractString, pos::Integer)::Char
    while pos > length(seed)
        prefixlen = pos - length(seed)
        n = isqrt(prefixlen * 2)
        if n * (1 + n) ÷ 2 < prefixlen
            n += 1
        end
        start = n * (n - 1) ÷ 2 + 1 # triangular number formula, +1 for 1-based indexing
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

    part[1] = prod(day08findchar(seed, i) for i in passstart:(passstart+passlength-1))

    bigstart = passstart + 100000000000000
    part[2] = prod(day08findchar(seed, i) for i in bigstart:(bigstart+passlength-1))

    return part # ["gvdnvpjdntspjdgd", "pjndgvtsppvntspj"]
end

@test day08() == ["gvdnvpjdntspjdgd", "pjndgvtsppvntspj"]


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
const CONN = let t = OffsetArray(zeros(UInt8, 256), 0:255)
    for (ch, m) in PIPES
        t[ch] = m
    end
    t
end
const PIPE_OF = let t = OffsetArray(zeros(UInt8, 16), 0:15)
    for (ch, m) in PIPES
        t[m] = ch
    end
    t
end
const MULT = let t = OffsetArray(zeros(Int, 256), 0:255)
    for (ch, m) in zip("|-F7LJ", (2, 3, 5, 7, 11, 13))
        t[Int(ch)] = m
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
        if (CONN[nb] & day09opposite(d)) != 0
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
        m = CONN[g[cur]]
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
        g[i] = PIPE_OF[mask]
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
                g[i] = PIPE_OF[mask]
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
        m = MULT[g[r, c]]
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
    return part # [8027335701, 8736555205]
end

@test day09() == [8027335701, 8736555205]

""" Representation of a single maze compartment with precomputed next cells and distances to the shelter """
struct Day10Maze
    next::Matrix{Int} # next[d, v]: cell reached from v going dir d (v itself if blocked)
    dist::Vector{Int} # steps from each cell to the shelter 'S' (-1 = unreachable)
    start::Int # @ symbol position
    goal::Int # 'S' symbol position
end
""" BFS from the source cell over the precomputed next matrix, returning distances to all cells """
function day10bfs(next::Matrix{Int}, source::Int)
    dist = fill(-1, size(next, 2))
    dist[source] = 0
    queue = [source]
    for v in queue # Julia allows queue to grow as long as we just keep iterating along it
        for d in 1:4
            u = next[d, v]
            if dist[u] < 0
                dist[u] = dist[v] + 1
                push!(queue, u)
            end
        end
    end
    return dist
end
""" Parse a single maze compartment from the input lines, given the column offset and width """
function day10parsemaze(lines, offset, width)
    grid = [lines[r][offset+c] for r in eachindex(lines), c in 1:width]
    cells = findall(!=('#'), grid)
    id = zeros(Int, size(grid))

    for (v, p) in enumerate(cells)
        id[p] = v
    end

    dirs = CartesianIndex.(((-1, 0), (1, 0), (0, -1), (0, 1)))
    next = Matrix{Int}(undef, 4, length(cells))

    for (v, p) in enumerate(cells), d in 1:4
        q = p + dirs[d]
        next[d, v] = checkbounds(Bool, id, q) && id[q] != 0 ? id[q] : v
    end

    start = id[findfirst(==('@'), grid)]
    goal = id[findfirst(==('S'), grid)]
    return Day10Maze(next, day10bfs(next, goal), start, goal) # compute part 1 paths on the fly with bfs here
end
const DAY10_MAX_DENSE = 2^22 # largest state space stored as a flat array instead of a Dict

""" A* over the joint positions of all robots, packed as broadcast states into an integer """
function broadcast_a_star(mazes::Vector{Day10Maze})
    all(m -> m.dist[m.start] >= 0, mazes) || return nothing

    k = length(mazes)
    sizes = [length(m.dist) for m in mazes]
    weights = ones(Int, k)
    for j in 2:k
        weights[j] = Base.checked_mul(weights[j-1], sizes[j-1])
    end
    nstates = Base.checked_mul(weights[k], sizes[k]) # error rather than silently overflow if input is too large

    # Indexing an array is much faster than hashing, but only pays off if it is not huge.
    bestg = nstates <= DAY10_MAX_DENSE ? zeros(Int32, nstates) : Dict{Int, Int}()
    # separate function, so it is compiled for the concrete type of bestg
    return day10search(mazes, bestg, sizes, weights)
end
""" The A* search. `bestg[state]` is 1 + fewest steps found so far, or 0 if not yet seen. """
function day10search(mazes, bestg, sizes, weights)
    k = length(mazes)
    start = 1 + sum((mazes[j].start - 1) * weights[j] for j in 1:k)
    goal = 1 + sum((mazes[j].goal - 1) * weights[j] for j in 1:k)
    h0 = maximum(m.dist[m.start] for m in mazes)

    bestg[start] = 1
    # buckets[f+1] holds (state, g) pairs with priority f, where g is 1 + steps as in bestg
    buckets = [Tuple{Int, Int}[] for _ in 0:h0]
    push!(buckets[h0+1], (start, 1))
    pos = zeros(Int, k)

    f = h0 # priority of current bucket heuristic for A* searching
    while f < length(buckets)
        bucket = buckets[f+1]
        while !isempty(bucket)
            state, g = pop!(bucket)
            bestg[state] == g || continue
            state == goal && return g - 1

            rest = state - 1
            for j in 1:k
                rest, p = divrem(rest, sizes[j])
                pos[j] = p + 1
            end

            for d in 1:4
                nextstate, h = 1, 0
                for j in 1:k
                    v = mazes[j].next[d, pos[j]]
                    nextstate += (v - 1) * weights[j]
                    h = max(h, mazes[j].dist[v])
                end

                old = get(bestg, nextstate, 0)
                if old == 0 || g + 1 < old
                    bestg[nextstate] = g + 1
                    nf = g + h # steps to nextstate (g) plus the heuristic
                    while length(buckets) <= nf
                        push!(buckets, Tuple{Int, Int}[])
                    end
                    push!(buckets[nf+1], (nextstate, g + 1))
                end
            end
        end
        f += 1
    end
    return nothing
end
function day10()
    regions = split(read(DATA_DIR * "day10.txt", String), "\n\n", keepempty = false)
    part1sums = zeros(Int, length(regions))
    part2best = zeros(Int, length(regions))
    part = [1, 1]

    Threads.@threads for i in eachindex(regions)
        lines = split(regions[i], "\n", keepempty = false)
        nrobots = count(==('@'), lines[2])
        step = length(lines[1]) ÷ nrobots # NB: adjacent maze compartments share a wall
        mazes = [day10parsemaze(lines, (j - 1) * step, step + 1) for j in 1:nrobots]
        part1sums[i] = sum(max(m.dist[m.start], 0) for m in mazes)
        part2best[i] = broadcast_a_star(mazes)
    end

    part[1] = prod(part1sums)
    part[2] = prod(part2best)

    return part # [27845836800, 684968400]
end

@test day10() == [27845836800, 684968400]

const DAY11_MAX_VALUE = typemax(Int) - 1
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
            ranges[n+=1] = r
        end
    end
    return resize!(ranges, n)
end
""" Store in `out` all inputs that this instruction maps into `ranges`. """
@inline function day11preimage!(out, ranges, (; s, c, lo, hi)::Day11Instruction)
    empty!(out)
    for r in ranges
        a, b = r.start, r.stop
        x, y = minmax(s * (a - c), s * (b - c))
        for piece in (max(x, lo):min(y, hi), # instruction to be conditionally applied
            a:min(b, lo-1), # skipped if below condition
            max(a, hi+1):b) # skipped if above condition
            isempty(piece) || push!(out, piece)
        end
    end
    return day11mergeranges!(out)
end
function day11()
    part = [0, 0]
    instructions = Day11Instruction[]

    for line in readlines(DATA_DIR * "day11.txt")
        t = split(line)
        add = t[4] == "+"
        c = parse(Int, t[add ? 5 : 3])
        lo, hi = -DAY11_MAX_VALUE, DAY11_MAX_VALUE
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

    current, next = [target:target], UnitRange{Int}[]

    for instr in Iterators.reverse(instructions)
        day11preimage!(next, current, instr)
        current, next = next, current
    end

    part = acc, sum(length, current; init = 0)
    return part # (6106578, 135267916605056)
end

@test day11() == (6106578, 135267916605056)

const STEPS = CartesianIndex.(((-1, 0), (1, 0), (0, 1), (0, -1))) # N, S, E, W
const OPPOSITE = (2, 1, 4, 3)
const UNREACHABLE = typemax(Int) ÷ 2 # bigger than max room dimension and safe to add to
""" Return the Cartesian indices of the doors in the n by n maze room. """
day12doorcells(n, m = n ÷ 2 + 1) = CartesianIndex.(((1, m), (n, m), (m, n), (m, 1)))
""" Door-to-door distances of a bottom level maze, via running a BFS from each door """
function day12mazedoors(maze)
    doors = day12doorcells(size(maze, 1))
    result = fill(UNREACHABLE, 4, 4)
    dist = similar(maze, Int)
    for (i, source) in enumerate(doors)
        fill!(dist, -1)
        dist[source] = 0
        queue = [source]
        for p in queue, step in STEPS # the queue grows while we iterate
            q = p + step
            if checkbounds(Bool, maze, q) && maze[q] != '#' && dist[q] < 0
                dist[q] = dist[p] + 1
                push!(queue, q)
            end
        end
        for (j, target) in enumerate(doors)
            dist[target] >= 0 && (result[i, j] = dist[target])
        end
    end
    return result
end
""" Push an item onto min-priority queue used for Dijkstra shortest paths. """
@inline function day12heappush!(heap, item)
    push!(heap, item)
    i = length(heap)
    while i > 1 && heap[i ÷ 2][1] > item[1]
        heap[i] = heap[i ÷ 2]
        i ÷= 2
    end
    heap[i] = item
end
""" Pop the smallest item from the min-priority queue used for Dijkstra shortest paths. """
@inline function day12heappop!(heap)
    top, last = heap[1], pop!(heap)
    isempty(heap) && return top
    i = 1
    while (child = 2i) <= length(heap)
        child < length(heap) && heap[child + 1][1] < heap[child][1] && (child += 1)
        heap[child][1] >= last[1] && break
        heap[i] = heap[child]
        i = child
    end
    heap[i] = last
    return top
end
""" Dijkstra door distances of a room, given its layout and distances defined by child rooms. """
function day12compose(layout, child, sources = 1:3)
    cells, ids = CartesianIndices(layout), LinearIndices(layout)
    doors = map(p -> ids[p], day12doorcells(size(layout, 1)))
    result = fill(UNREACHABLE, 4, 4)
    result[4, 4] = 0
    cost = Matrix{Int}(undef, 4, length(layout)) # [entry side, cell]
    heap = NTuple{3,Int}[]                       # (cost, entry side, cell)

    for source in sources
        fill!(cost, UNREACHABLE)
        cost[source, doors[source]] = 0
        push!(empty!(heap), (0, source, doors[source]))

        while !isempty(heap)
            c, entry, cell = day12heappop!(heap)
            c == cost[entry, cell] || continue
            room = layout[cell]
            for exit in 1:4
                q = cells[cell] + STEPS[exit]
                (exit != entry && checkbounds(Bool, layout, q)) || continue
                side, next, nextcost = OPPOSITE[exit], ids[q], c + child[entry, exit, room] + 1
                if nextcost < cost[side, next]
                    cost[side, next] = nextcost
                    day12heappush!(heap, (nextcost, side, next))
                end
            end
        end

        for (target, cell) in enumerate(doors)
            best = minimum(cost[e, cell] + child[e, target, layout[cell]] for e in 1:4)
            result[source, target] = result[target, source] = min(best, UNREACHABLE)
        end
    end
    return result
end
function day12()
    """ Helper function to make matrix from input text representing the maze rooms. """
    @inline parsemap(block) = stack(split(block, '\n', keepempty = false), dims = 1)

    blocks = split(read(DATA_DIR * "day12.txt", String), "\n\n", keepempty = false)
    names = [block[findfirst('"', block) + 1] for block in blocks[1:3:end]]
    index = Dict(names .=> eachindex(names))
    layouts = [map(c -> index[c], parsemap(block)) for block in blocks[2:3:end]]
    dists = stack([day12mazedoors(parsemap(block)) for block in blocks[3:3:end]])

    for _ in 1:8 # 8 expansions of the maze distances per puzzle iteration
        dists = stack([day12compose(layout, dists) for layout in layouts])
    end

    # T is top level starting room before expansion, and W -> E direction is 4, 3
    return  day12compose(layouts[index['T']], dists, (4,))[4, 3] # 887829690786102
end

@test day12() == 887829690786102

function time2026()
    tsum = 0.0
    println(" Day     Seconds\n=================")
    for f in [day01, day02, day03, day04, day05, day06, day07, day08, day09, day10, day11, day12]
        t = @belapsed $f()
        println(f, "   ", t)
        tsum += t
    end
    println("=================\nTotal   ", tsum)
end

time2026()

