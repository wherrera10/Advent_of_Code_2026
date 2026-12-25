using BenchmarkTools

using SparseArrays

const DATA_DIR = "~/aoc_2026/data/"

const XY = Tuple{Int, Int}

function day07()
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

    # Every constraint is a linear equation in the unknown points, so solve all together.
    index = Dict(name => i for (i, name) in enumerate(allnames))
    rows, cols, coefficients = Int[], Int[], Float64[]
    rhs = XY[]

    """ Add the equation: sum of coefficient * point[name] == value """
    function addequation!(value, terms...)
        push!(rhs, value)
        for (name, coefficient) in terms
            push!(rows, length(rhs))
            push!(cols, index[name])
            push!(coefficients, coefficient)
        end
    end

    for (name, point) in locations
        addequation!(point, name => 1)
    end
    for (location, ref_location, offset) in deltas
        addequation!(offset, location => 1, ref_location => -1)
    end
    for (midpoint, loc1, loc2) in orderings
        addequation!((0, 0), midpoint => 2, loc1 => -1, loc2 => -1)
    end

    A = sparse(rows, cols, coefficients, length(rhs), length(index))
    # some names may be left undetermined by the clues; \ still finds a solution
    coords = A \ [p[k] for p in rhs, k in 1:2]

    part = [Tuple(round.(Int, coords[index[name], :])) for name in ("SHOVEL", "X")]

    return part # [(17517, 15487), (15699, 13150)]
end


@show day07()

@btime day07()
