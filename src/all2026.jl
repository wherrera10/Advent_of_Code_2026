"""
 Day     Seconds
=================
day01   3.02e-5
day02   2.53e-5
day03   0.0010203
day04   0.000702
day05   0.0005891
day06   0.0005435
day07   0.004993
day08   2.51e-5
day09   0.0146939
day10   0.0149727
day11   0.0034127
day12   0.0064193
=================
Total   0.0474271
"""

using BenchmarkTools, HiGHS, JuMP

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"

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


""" Find the shortest repeating instructions that can generate input sequence """
function day04shortestsequence(input::AbstractString)
    seq = collect(input)
    seqlength = length(seq)
    instructions = Char[]

    all(==('?'), seq) && return 1 # if all characters '?' then shortest sequence is 1

    for len in 1:(seqlength-1)
        empty!(instructions) # recycle instruction variable to reduce allocations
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


function day05()
    part = [0, 0]
    matchdigits, replacedigits, divs, muls, appends = Int[], Int[], Int[], Int[], Int[]
    octs, bksp = false, false

    buttontexts = split(read(DATA_DIR*"day05.txt", String), r"[\s\[\]]+", keepempty = false)

    for s in buttontexts
        if contains(s, "->")
            d1, d2 = parse(Int, s[1:1]), parse(Int, s[4:end]) # assuming the format is "x->y"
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

    foundvalues = falses(10000) # array to track which foundvalues are present
    foundvalues[1] = true # initial value 0 is present
    workingvalues = copy(foundvalues) # array to track values being worked on
    newvalues = falses(10000)
    numcount = 1
    digbuf = zeros(Int, 5)

    for press in 1:100
        newvalues .= false
        for i in 1:10000
            !workingvalues[i] && continue
            val = i - 1
            for (m, r) in zip(matchdigits, replacedigits)
                digits!(digbuf, val)
                d = @view digbuf[1:(val>999 ? 4 : val>99 ? 3 : val>9 ? 2 : 1)]
                n = evalpoly(10, replace(d, m => r))
                n < 10000 && !foundvalues[n+1] && (newvalues[n+1] = true)
            end
            for d in divs
                n = val ÷ d
                n < 10000 && !foundvalues[n+1] && (newvalues[n+1] = true)
            end
            for m in muls
                n = val * m
                n < 10000 && !foundvalues[n+1] && (newvalues[n+1] = true)
            end
            for a in appends
                n = 10 * val + a
                n < 10000 && !foundvalues[n+1] && (newvalues[n+1] = true)
            end
            if octs
                n = evalpoly(10, digits!(digbuf, val, base = 8))
                n < 10000 && !foundvalues[n+1] && (newvalues[n+1] = true)
            end
            if bksp
                n = val ÷ 10
                n < 10000 && !foundvalues[n+1] && (newvalues[n+1] = true)
            end
        end

        foundvalues .|= newvalues
        if press == 3
            part[1] = sum(i - 1 for i in 1:1000 if foundvalues[i])
        end
        newcount = count(foundvalues)
        if newcount == numcount
            part[2] = sum(i - 1 for i in 1:10000 if foundvalues[i])
            break
        end
        numcount = newcount
        workingvalues .= newvalues
    end

    return part # [21665, 40020712]
end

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

const XY = Tuple{Int, Int}
function day07()
    part = [(0, 0), (0, 0)]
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

    # Set up JuMP model for constraint satisfaction
    model = Model(HiGHS.Optimizer)
    set_silent(model)

    # Create variables for each location's x and y coordinates
    @variable(model, locx[name in allnames])
    @variable(model, locy[name in allnames])

    # Add constraints for specified locations
    for (name, (x, y)) in locations
        @constraint(model, locx[name] == x)
        @constraint(model, locy[name] == y)
    end

    # Add constraints for relative positions (offset from another location)
    for (location, ref_location, (dx, dy)) in deltas
        @constraint(model, locx[location] == locx[ref_location] + dx)
        @constraint(model, locy[location] == locy[ref_location] + dy)
    end

    # Add constraints for midpoint locations (between two locations)
    for (midpoint, loc1, loc2) in orderings
        @constraint(model, locx[midpoint] == (locx[loc1] + locx[loc2]) / 2)
        @constraint(model, locy[midpoint] == (locy[loc1] + locy[loc2]) / 2)
    end

    # Solve the model
    optimize!(model)

    # Extract SHOVEL location
    shovelx = Int(round(value(locx["SHOVEL"])))
    shovely = Int(round(value(locy["SHOVEL"])))

    part[1] = (shovelx, shovely)
    # Extract X location
    xx = Int(round(value(locx["X"])))
    xy = Int(round(value(locy["X"])))

    part[2] = (xx, xy)

    return part # [(17517, 15487), (15699, 13150)]
end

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

    return part
end


const DAY09_DIRECTIONS = ((-1, 0), (1, 0), (0, -1), (0, 1))
const DAY09_FORWARDS = (1, 2, 3, 4)
const DAY09_BACKWARDS = (2, 1, 4, 3)

const DAY09_TRACES = (
    (symbol = '|', weight = 2, ends = 1 | 2),
    (symbol = '-', weight = 3, ends = 4 | 8),
    (symbol = 'F', weight = 5, ends = 2 | 8),
    (symbol = '7', weight = 7, ends = 2 | 4),
    (symbol = 'L', weight = 11, ends = 1 | 8),
    (symbol = 'J', weight = 13, ends = 1 | 4),
)

@enum Day09LinkState UNKNOWN LINKED UNLINKED

""" Struct representing a graph (circuit board) and the states of links between tiles """
mutable struct Day09Grid
    tiles::Matrix{Char}
    ncells::Int
    links::Array{Day09LinkState, 3} # indexed by (direction, row, col)
    nlinks::Int
    otherend::Vector{Int} # for each chain end, the other end
    hamiltonian::Bool # true if it should form a single loop for part 2
end

function day09()
    part = [0, 0]
    mat = stack(readlines(DATA_DIR*"day09.txt"), dims = 1)
    nrows, ncols = size(mat)

    """ Check if an object at (row, col) is an actual tile (not '#' and within bounds) """
    @inline istile(g, row, col) = checkbounds(Bool, g.tiles, row, col) && g.tiles[row, col] != '#'

    """ Set the state of a link between two tiles """
    function linktile!(g::Day09Grid, row, col, dir, state::Day09LinkState)
        current = g.links[dir, row, col]
        current == state && return

        dr, dc = DAY09_DIRECTIONS[dir]
        g.hamiltonian && state == LINKED && joinchains!(g, id(row, col), id(row + dr, col + dc))
        g.links[dir, row, col] = state
        if istile(g, row + dr, col + dc)
            g.links[DAY09_BACKWARDS[dir], row+dr, col+dc] = state
        end
        return
    end

    """ Join two chains at their ends """
    function joinchains!(g::Day09Grid, a, b)
        end_a = g.otherend[a]
        end_b = g.otherend[b]
        if end_a == b
            g.nlinks + 1 == g.ncells || error("loop closed early")
        else
            g.otherend[end_a] = end_b
            g.otherend[end_b] = end_a
        end
        g.nlinks += 1
    end

    """ Construct a Day09Grid object from a matrix of tiles and a hamiltonian flag """
    function makegraph!(tiles::Matrix{Char}, hamiltonian::Bool)
        rows, cols = size(tiles)
        g = Day09Grid(tiles, count(!=('#'), tiles), fill(UNKNOWN, 4, rows, cols), 0,
            collect(1:(rows*cols)), hamiltonian)

        for row in 1:rows, col in 1:cols
            istile(g, row, col) || continue
            shape = findfirst(s -> s.symbol == tiles[row, col], DAY09_TRACES)
            for dir in DAY09_FORWARDS
                dr, dc = DAY09_DIRECTIONS[dir]
                istile(g, row + dr, col + dc) || linktile!(g, row, col, dir, UNLINKED)
                if shape !== nothing
                    linked = DAY09_TRACES[shape].ends & (1 << (dir - 1)) != 0
                    linktile!(g, row, col, dir, linked ? LINKED : UNLINKED)
                end
            end
        end
        return g
    end

    """ Compute a unique ID for the cell at (row, col) """
    id(row, col) = (row - 1) * ncols + col

    """ Forbid a link that would close the loop before it covers every cell """
    function blockclosing!(g::Day09Grid, row, col)
        changed = false
        g.nlinks + 1 < g.ncells || return changed
        for dir in DAY09_FORWARDS
            g.links[dir, row, col] == UNKNOWN || continue
            dr, dc = DAY09_DIRECTIONS[dir]
            if g.otherend[id(row, col)] == id(row + dr, col + dc)
                linktile!(g, row, col, dir, UNLINKED)
                changed = true
            end
        end
        return changed
    end

    """ Reduce the links in the grid until no more changes occur """
    function reducelinks!(g::Day09Grid)
        changed = true
        while changed
            changed = false
            for row in 1:nrows
                for col in 1:ncols
                    istile(g, row, col) || continue

                    num_yes = count(d -> g.links[d, row, col] == LINKED, DAY09_FORWARDS)
                    num_unknown = count(d -> g.links[d, row, col] == UNKNOWN, DAY09_FORWARDS)
                    num_unknown == 0 && continue

                    if num_yes == 2
                        forced = UNLINKED
                    elseif num_yes + num_unknown == 2
                        forced = LINKED
                    else
                        if g.hamiltonian
                            changed |= blockclosing!(g, row, col)
                        end
                        continue
                    end

                    for dir in DAY09_FORWARDS
                        if g.links[dir, row, col] == UNKNOWN
                            linktile!(g, row, col, dir, forced)
                        end
                    end
                    changed = true
                end
            end
        end
    end

    """ Calculate the total weight of the grid based on the completed tiles """
    function calctime(g::Day09Grid)
        total = UInt64(0)

        for row in 1:nrows, col in 1:ncols
            linked = 0

            for dir in DAY09_FORWARDS
                if g.links[dir, row, col] == LINKED
                    linked |= (1 << (dir - 1))
                end
            end

            shape = findfirst(s -> s.ends == linked, DAY09_TRACES)
            if shape !== nothing
                # 1 + zero-based row + zero-based column * 1000
                total += UInt64(DAY09_TRACES[shape].weight) * UInt64(row + (col - 1) * 1000)
            end
        end

        return total
    end


    gpart1 = makegraph!(mat, false)
    reducelinks!(gpart1)
    part[1] = calctime(gpart1)

    gpart2 = makegraph!(mat, true)
    reducelinks!(gpart2)
    part[2] = calctime(gpart2)
    return part # [8027335701, 8736555205]
end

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
""" A* over the joint positions of all robots, packed as broadcast states into an integer """
function broadcast_a_star(mazes::Vector{Day10Maze})
    all(m -> m.dist[m.start] >= 0, mazes) || return nothing

    k = length(mazes)
    sizes = [length(m.dist) for m in mazes]
    weights = ones(Int, k)
    for j in 2:k
        weights[j] = Base.checked_mul(weights[j-1], sizes[j-1])
    end
    Base.checked_mul(weights[k], sizes[k])   # error rather than silently overflow if input is too large

    start = 1 + sum((mazes[j].start - 1) * weights[j] for j in 1:k)
    goal = 1 + sum((mazes[j].goal - 1) * weights[j] for j in 1:k)
    h0 = maximum(m.dist[m.start] for m in mazes)

    bestg = Dict(start => 0)
    # buckets[f+1] holds (state, g) pairs with priority f
    buckets = [Tuple{Int, Int}[] for _ in 0:h0]
    push!(buckets[h0+1], (start, 0))
    pos = zeros(Int, k)

    f = h0 # priority of the current bucket
    while f < length(buckets)
        bucket = buckets[f+1]
        while !isempty(bucket)
            state, g = pop!(bucket)
            bestg[state] == g || continue
            state == goal && return g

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

                if g + 1 < get(bestg, nextstate, typemax(Int))
                    bestg[nextstate] = g + 1
                    nf = g + 1 + h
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
    return part
end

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
""" Push an item onto heap (used to memoize shortest paths). """
@inline function day12heappush!(heap, item)
    push!(heap, item)
    i = length(heap)
    while i > 1 && heap[i ÷ 2][1] > item[1]
        heap[i] = heap[i ÷ 2]
        i ÷= 2
    end
    heap[i] = item
end
""" Pop the smallest item from the min-heap used to memoize shortest paths. """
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
""" Door distances of a room, given its layout and distances defined by child rooms. """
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

