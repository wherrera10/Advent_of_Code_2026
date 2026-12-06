using BenchmarkTools
using Graphs

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"

function day06()
    part = [0, 0, 0]
    nodenumbers = [parse.(Int, split(line, r"[\-,]+", keepempty=false)) for line in readlines(DATA_DIR * "day06.txt")]
    maxid = maximum(maximum, nodenumbers)
    g = SimpleGraph(maxid)
    for nodes in nodenumbers
        u = nodes[1]
        for v in nodes[2:end]
            add_edge!(g, u, v) # bidirectional by default in SimpleGraph
        end
    end
    deg = degree(g)
    sidelength = isqrt(count(>(0), deg))

    # grid coordinates from distances to two adjacent corners
    corners = findall(==(2), deg)
    d1 = gdistances(g, corners[1])
    adj = corners[findfirst(v -> d1[v] == sidelength - 1, corners)]
    d2 = gdistances(g, adj)

    # part 1: the middle of the grid (unique for odd sidelengths)
    function pos(v)
        x = (d1[v] - d2[v] + sidelength - 1) ÷ 2
        return (x, d1[v] - x)
    end

    mid = sidelength ÷ 2
    part[1] = findfirst(v -> deg[v] > 0 && pos(v) == (mid, mid), eachindex(deg))

    # part 2: only the pinned vertices and the target need to be transformed
    affinetransform(x, y, swap, sx, sy) = swap ? (sx * y, sy * x) : (sx * x, sy * y)

    pins = ((1, 47, 30), (2, 29, 59), (3, 56, 35)) # the light coordinates needed
    target = 2026
    a = pins[1] # Fix pin 1, then transform til pins 2 and 3 are in place

    for swap in (false, true), sx in (-1, 1), sy in (-1, 1)
        ta = affinetransform(pos(a[1])..., swap, sx, sy)
        dx, dy = a[2] - ta[1], a[3] - ta[2]
        satisfied = true

        for p in pins
            t = affinetransform(pos(p[1])..., swap, sx, sy)
            if (t[1] + dx, t[2] + dy) != (p[2], p[3])
                satisfied = false
                break
            end
        end

        if satisfied
            t = affinetransform(pos(target)..., swap, sx, sy)
            part[2:3] .= (t[1] + dx, t[2] + dy)
            break
        end
    end

    return part
end

@show day06()

@btime day06()
