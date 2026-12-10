""" Note: the blocking of early loop closure algorithm coding is from the Pascal code at
	https://github.com/apprenticewiz/AOC2026/tree/main/day09
"""

using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"


const UP, DOWN, LEFT, RIGHT = 1, 2, 3, 4
const DIRECTIONS = UP:RIGHT
const DELTA = ((-1, 0), (1, 0), (0, -1), (0, 1))
const BACK = (DOWN, UP, RIGHT, LEFT)

""" Return an integer representing a set of directions as a bit bitmask """
bitmask(dirs...) = reduce(|, (1 << (d - 1) for d ∈ dirs))

const TRACES = (
	(symbol = '|', weight = 2, ends = bitmask(UP, DOWN)),
	(symbol = '-', weight = 3, ends = bitmask(LEFT, RIGHT)),
	(symbol = 'F', weight = 5, ends = bitmask(DOWN, RIGHT)),
	(symbol = '7', weight = 7, ends = bitmask(DOWN, LEFT)),
	(symbol = 'L', weight = 11, ends = bitmask(UP, RIGHT)),
	(symbol = 'J', weight = 13, ends = bitmask(UP, LEFT)),
)

@enum Day09LinkState UNKNOWN YES NO

""" Enum representing a graph (circuit board)and the state of a link between any two vertices (tiles): UNKNOWN, YES, or NO """
mutable struct Day09Grid
	tiles::Matrix{Char}
	links::Array{Day09LinkState, 3} # indexed by (direction, row, col)
	partner::Vector{Int} # for each chain end, the other end
	ncells::Int
	nlinks::Int
	makesingleloop::Bool # true for part 2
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

        dr, dc = DELTA[dir]
        if g.makesingleloop && state == YES
            joinchains!(g, id(row, col), id(row + dr, col + dc))
        end
        g.links[dir, row, col] = state
        if istile(g, row + dr, col + dc)
            g.links[BACK[dir], row+dr, col+dc] = state
        end
        return
    end

    """ Join two chains at their ends """
    function joinchains!(g::Day09Grid, a, b)
        end_a = g.partner[a]
        end_b = g.partner[b]
        if end_a == b
            g.nlinks + 1 == g.ncells || error("loop closed early")
        else
            g.partner[end_a] = end_b
            g.partner[end_b] = end_a
        end
        g.nlinks += 1
    end

    """ Construct a Day09Grid object from a matrix of tiles and a makesingleloop flag """
    function makegraph!(tiles::Matrix{Char}, makesingleloop::Bool)
        rows, cols = size(tiles)
        g = Day09Grid(tiles, fill(UNKNOWN, 4, rows, cols), collect(1:(rows*cols)),
            count(!=('#'), tiles), 0, makesingleloop)

        for row ∈ 1:rows, col ∈ 1:cols
            istile(g, row, col) || continue
            shape = findfirst(s -> s.symbol == tiles[row, col], TRACES)
            for dir ∈ DIRECTIONS
                dr, dc = DELTA[dir]
                istile(g, row + dr, col + dc) || linktile!(g, row, col, dir, NO)
                if shape !== nothing
                    linked = TRACES[shape].ends & bitmask(dir) != 0
                    linktile!(g, row, col, dir, linked ? YES : NO)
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
		for dir ∈ DIRECTIONS
			g.links[dir, row, col] == UNKNOWN || continue
			dr, dc = DELTA[dir]
			if g.partner[id(row, col)] == id(row + dr, col + dc)
				linktile!(g, row, col, dir, NO)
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
			for row ∈ 1:nrows
				for col ∈ 1:ncols
					istile(g, row, col) || continue

					num_yes = count(d -> g.links[d, row, col] == YES, DIRECTIONS)
					num_unknown = count(d -> g.links[d, row, col] == UNKNOWN, DIRECTIONS)
					num_unknown == 0 && continue

					if num_yes == 2
						forced = NO
					elseif num_yes + num_unknown == 2
						forced = YES
					else
						if g.makesingleloop
							changed |= blockclosing!(g, row, col)
						end
						continue
					end

					for dir ∈ DIRECTIONS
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
		for row ∈ 1:nrows, col ∈ 1:ncols
			linked = 0
			for dir ∈ DIRECTIONS
				if g.links[dir, row, col] == YES
					linked |= bitmask(dir)
				end
			end
			shape = findfirst(s -> s.ends == linked, TRACES)
			if shape !== nothing
				# 1 + zero-based row + zero-based column * 1000
				total += UInt64(TRACES[shape].weight) * UInt64(row + (col - 1) * 1000)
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

@show day09()

@btime day09()
