using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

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

@show day10()

@btime day10()
