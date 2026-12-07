using BenchmarkTools
using JuMP
using HiGHS

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"

const XY = Tuple{Int, Int}

function day07()
    part = [(0, 0), (0, 0)]
    inputtext = readlines(DATA_DIR*"day07.txt")
    locations = Dict{AbstractString, XY}()
    deltas = Vector{Tuple{AbstractString, AbstractString, XY}}()
    orderings = Vector{Tuple{AbstractString, AbstractString, AbstractString}}()
    all_location_names = Set{AbstractString}()

    for instruction in inputtext
        if contains(instruction, "from")
            arr = split(instruction, r"\s|,", keepempty=false)
            n1, n2 = arr[1], arr[end]
            x, y = parse(Int, arr[3]), parse(Int, arr[4])
            push!(deltas, (n1, n2, (x, y)))
            push!(all_location_names, n1, n2)
        elseif contains(instruction, "between")
            arr = split(instruction, r"\s|,", keepempty=false)
            n1, n2, n3 = arr[1], arr[4], arr[end]
            push!(orderings, (n1, n2, n3))
            push!(all_location_names, n1, n2, n3)
        elseif contains(instruction, "at")
            arr = split(instruction, r"\s|,", keepempty=false)
            n1 = arr[1]
            x, y = parse(Int, arr[4]), parse(Int, arr[end])
            locations[n1] = (x, y)
            push!(all_location_names, n1)
        else
            error("Unknown instruction: $instruction")
        end
    end

    # Set up JuMP model for constraint satisfaction
    model = Model(HiGHS.Optimizer)
    set_silent(model)
    
    # Create variables for each location's x and y coordinates
    @variable(model, loc_x[name in all_location_names])
    @variable(model, loc_y[name in all_location_names])
    
    # Add constraints for known locations
    for (name, (x, y)) in locations
        @constraint(model, loc_x[name] == x)
        @constraint(model, loc_y[name] == y)
    end
    
    # Add constraints for relative positions (offset from another location)
    for (location, ref_location, (dx, dy)) in deltas
        @constraint(model, loc_x[location] == loc_x[ref_location] + dx)
        @constraint(model, loc_y[location] == loc_y[ref_location] + dy)
    end
    
    # Add constraints for midpoint locations (between two locations)
    for (midpoint, loc1, loc2) in orderings
        @constraint(model, loc_x[midpoint] == (loc_x[loc1] + loc_x[loc2]) / 2)
        @constraint(model, loc_y[midpoint] == (loc_y[loc1] + loc_y[loc2]) / 2)
    end
    
    # Solve the model
    optimize!(model)
    
    # Extract SHOVEL location
    shovel_x = Int(round(value(loc_x["SHOVEL"])))
    shovel_y = Int(round(value(loc_y["SHOVEL"])))
    
    part[1] = (shovel_x, shovel_y)
    
    # Extract X location
    x_x = Int(round(value(loc_x["X"])))
    x_y = Int(round(value(loc_y["X"])))

    part[2] = (x_x, x_y)


    return part
end

@show day07()

@btime day07()
