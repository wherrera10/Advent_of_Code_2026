using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"


const DAY09_DIRECTIONS = ((-1, 0), (1, 0), (0, -1), (0, 1))
const DAY09_FORWARDS = (1, 2, 3, 4)
const DAY09_BACKWARDS = (2, 1, 4, 3)

const TRACES = (
	(symbol = '|', weight = 2, ends = 1 | 2),
	(symbol = '-', weight = 3, ends = 4 | 8),
	(symbol = 'F', weight = 5, ends = 2 | 8),
	(symbol = '7', weight = 7, ends = 2 | 4),
	(symbol = 'L', weight = 11, ends = 1 | 8),
	(symbol = 'J', weight = 13, ends = 1 | 4),
)

@enum Day09LinkState UNKNOWN LINKED UNLINKED

""" Enum representing a graph (circuit board) and the state of a link between any two tiles """
mutable struct Day09Grid
	tiles::Matrix{Char}
	ntiles::Int # number of tiles in the grid not counting obstructions
	links::Array{Day09LinkState, 3} # indexed by (direction, row, col)
	nlinks::Int # link count
	hamiltonian::Bool # true if it should form a single loop for part 2
	otherend::Vector{Int} # for each chain end, the other end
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
            g.nlinks + 1 == g.ntiles || error("loop closed early")
        else
            g.otherend[end_a] = end_b
            g.otherend[end_b] = end_a
        end
        g.nlinks += 1
    end

    """ Construct a Day09Grid object from a matrix of tiles and a hamiltonian flag """
    function makegraph!(tiles::Matrix{Char}, hamiltonian::Bool)
        rows, cols = size(tiles)
        g = Day09Grid(tiles, fill(UNKNOWN, 4, rows, cols), collect(1:(rows*cols)),
            count(!=('#'), tiles), 0, hamiltonian)

        for row ∈ 1:rows, col ∈ 1:cols
            istile(g, row, col) || continue
            shape = findfirst(s -> s.symbol == tiles[row, col], TRACES)
            for dir ∈ DAY09_FORWARDS
                dr, dc = DAY09_DIRECTIONS[dir]
                istile(g, row + dr, col + dc) || linktile!(g, row, col, dir, UNLINKED)
                if shape !== nothing
                    linked = TRACES[shape].ends & (1 << (dir - 1)) != 0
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
		g.nlinks + 1 < g.ntiles || return changed
		for dir ∈ DAY09_FORWARDS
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
			for row ∈ 1:nrows
				for col ∈ 1:ncols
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

					for dir ∈ DAY09_FORWARDS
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

			for dir ∈ DAY09_FORWARDS
				if g.links[dir, row, col] == LINKED
					linked |= (1 << (dir - 1))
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
