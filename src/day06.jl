using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"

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
        @inline transform(p) = mirrordiagonal ? (mirrorxaxis * p[2], mirroryaxis * p[1]) :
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

@show day06()

@btime day06()
