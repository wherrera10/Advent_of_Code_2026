using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"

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
    buckets = [Tuple{Int,Int}[] for _ in 0:h0]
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
                        push!(buckets, Tuple{Int,Int}[])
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
    regions = split(read(DATA_DIR * "day10.txt", String), "\n\n", keepempty=false)
    part = [1, 1]

    for (i, region) in enumerate(regions)
        lines = split(region, "\n", keepempty = false)
        nrobots = count(==('@'), lines[2])
        step = length(lines[1]) ÷ nrobots # NB: adjacent maze compartments share a wall
        mazes = [day10parsemaze(lines, (j - 1) * step, step + 1) for j in 1:nrobots]

        part[1] *= sum(max(m.dist[m.start], 0) for m in mazes)

        if part[2] != 0
            steps = broadcast_a_star(mazes)
            if isnothing(steps)
                @warn "No route to all shelters in region $i"
                part[2] = 0
            else
                part[2] *= steps
            end
        end
    end

    return part # [27845836800, 684968400]
end

@show day10()

@btime day10()
