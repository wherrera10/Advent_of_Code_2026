using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"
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

@show day12()

@btime day12()
