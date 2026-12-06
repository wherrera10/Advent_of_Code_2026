using BenchmarkTools
using Graphs

const DATA_DIR = "~/aoc_2026/data/"

function day06()
	part = [0, 0, 0]
	nodenumbers = [parse.(Int, split(line, r"[\-,]+", keepempty = false)) for line in readlines(DATA_DIR * "day06.txt")]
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

    # gdistances is a Graphs function that computes shortest path distances
	corners = findall(==(2), deg)
	d1 = gdistances(g, corners[1])
	adj = corners[findfirst(v -> d1[v] == sidelength - 1, corners)]
	d2 = gdistances(g, adj)

	# part 1: the middle of the grid (unique for odd sidelengths)
	
    """ Get grid's (x, y) for vertex v from distances to corners using trilateration """
	@inline function pos(v)
		x = (d1[v] - d2[v] + sidelength - 1) ÷ 2
		return (x, d1[v] - x)
	end
	mid = sidelength ÷ 2
	part[1] = findfirst(v -> deg[v] > 0 && pos(v) == (mid, mid), eachindex(deg))

	# part 2: only the pinned vertices and the target need to be transformed
	
    pin1, pin2, pin3 = (1, 47, 30), (2, 29, 59), (3, 56, 35) # light coordinates to align

    # reflections on diagonal, x axis, and y axis
	for diagonal in (false, true), mirrorx in (-1, 1), mirrory in (-1, 1) # try all transformations

        """ apply an affine transformation to 2D point p with optional reflections """
    	@inline transform(p) = diagonal ? (mirrorx * p[2], mirrory * p[1]) : (mirrorx * p[1], mirrory * p[2])

        t1, t2, t3 = transform(pos(pin1[1])), transform(pos(pin2[1])), transform(pos(pin3[1]))
		dx, dy = pin1[2] - t1[1], pin1[3] - t1[2]
        if t2[1] + dx == pin2[2] && t2[2] + dy == pin2[3] && t3[1] + dx == pin3[2] && t3[2] + dy == pin3[3]
			t2026 = transform(pos(2026))
			part[2:3] .= (t2026[1] + dx, t2026[2] + dy)
			break
		end
	end

	return part
end

@show day06()

@btime day06()
