""" Note: this is slow(4.5 sec) so will be replaced with a fast version soon if I make one. """

using BenchmarkTools

using Graphs

const DATA_DIR = "~/aoc_2026/data/"

""" Take first 3 chars starting at index i, return number from 0 to 999 """
@inline day01d3parse(s, i) = (s[i] - '0') * 100 + (s[i+1] - '0') * 10 + (s[i+2] - '0')


function day10()
    part = [0, 0]
    regions = split(read(DATA_DIR*"day10.txt", String), r"\n\n", keepempty = false)
    subregions = [Matrix{Char}[] for r in regions]
    subgraphs = [SimpleGraph[] for r in regions]
    c2v = [Dict{Tuple{Int, Int}, Int}[] for r in regions]
    for (i, r) in enumerate(regions)
        lines = split(r, "\n", keepempty = false)
        nrobots = count(c -> c == '@', lines[2])
        rrows, rcols = length(lines), length(lines[1]) ÷ nrobots + 1
        for j in 1:nrobots
            submat = Matrix{Char}(undef, rrows, rcols)
            for r in 1:rrows
                for c in 1:rcols
                    submat[r, c] = lines[r][(j-1)*rcols + c - (j - 1)]
                end
            end
            push!(subregions[i], submat)
            push!(c2v[i], Dict{Tuple{Int, Int}, Int}())
            next_vertex = 1
            for r in 1:rrows
                for c in 1:rcols
                    if submat[r, c] != '#'
                        c2v[i][end][(r, c)] = next_vertex
                        next_vertex += 1
                    end
                end
            end
            g = SimpleGraph(next_vertex - 1)

            push!(subgraphs[i], g)
            for r in 1:rrows
                for c in 1:rcols
                    if submat[r, c] != '#'
                        for (dr, dc) in ((-1, 0), (1, 0), (0, -1), (0, 1))
                            nr, nc = r + dr, c + dc
                            if 1 <= nr <= rrows && 1 <= nc <= rcols &&
                               submat[nr, nc] != '#'
                                add_edge!(g, c2v[i][end][(r, c)], c2v[i][end][(nr, nc)])
                            end
                        end
                    end
                end
            end
        end
    end
    part[1] = 1
    for i in eachindex(subgraphs)
        tot = 0
        for j in eachindex(subgraphs[i])
            g = subgraphs[i][j]
            startpos = findfirst(x -> x == '@', subregions[i][j])
            startvertex = c2v[i][j][(startpos[1], startpos[2])]
            endpos = findfirst(x -> x == 'S', subregions[i][j])
            endvertex = c2v[i][j][(endpos[1], endpos[2])]
            path = a_star(g, startvertex, endvertex)
            tot += length(path)
        end
        part[1] *= tot
    end

    function a_star_broadcast(region)
        mazes = subregions[region]
        starts = Tuple([findfirst(x -> x == '@', maze) for maze in mazes])
        goals = Tuple([findfirst(x -> x == 'S', maze) for maze in mazes])

        if starts == goals
            return 0
        end

        directions = (
            (-1, 0),
            (1, 0),
            (0, -1),
            (0, 1),
        )

        remainingdistances = [
            dijkstra_shortest_paths(
                subgraphs[region][j],
                c2v[region][j][(goals[j][1], goals[j][2])],
            ).dists
            for j in eachindex(mazes)
        ]

        heuristic(state) = maximum(
            remainingdistances[j][
                c2v[region][j][(state[j][1], state[j][2])]
            ]
            for j in eachindex(state)
        )

        function neighbors(state)
            result = Vector{typeof(state)}()
            for (dr, dc) in directions
                next_positions = Vector{CartesianIndex{2}}(undef, length(state))

                for j in eachindex(state)
                    position = state[j]
                    nr, nc = position[1] + dr, position[2] + dc
                    maze = mazes[j]

                    if 1 <= nr <= size(maze, 1) &&
                       1 <= nc <= size(maze, 2) &&
                       maze[nr, nc] != '#'
                        next_positions[j] = CartesianIndex(nr, nc)
                    else
                        next_positions[j] = position
                    end
                end

                next_state = Tuple(next_positions)
                if next_state != state
                    push!(result, next_state)
                end
            end
            return result
        end

        openstates = [starts]
        openg = [0]
        openf = [heuristic(starts)]
        bestg = Dict(starts => 0)

        while !isempty(openstates)
            _, index = findmin(openf)
            state = openstates[index]
            g = openg[index]

            deleteat!(openstates, index)
            deleteat!(openg, index)
            deleteat!(openf, index)

            if g != get(bestg, state, typemax(Int))
                continue
            end
            if state == goals
                return g
            end

            nextg = g + 1
            for next_state in neighbors(state)
                if nextg < get(bestg, next_state, typemax(Int))
                    bestg[next_state] = nextg
                    push!(openstates, next_state)
                    push!(openg, nextg)
                    push!(openf, nextg + heuristic(next_state))
                end
            end
        end

        return nothing
    end

    part[2] = 1
    for i in eachindex(subgraphs)
        steps = a_star_broadcast(i)
        if isnothing(steps)
            @warn "No route to all shelters" region=i
            part[2] = 0
            break
        end
        part[2] *= steps
    end

    return part # [27845836800, 684968400]
end


@show day10()

@btime day10()
