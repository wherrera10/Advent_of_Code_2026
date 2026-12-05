using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"


function day04()
    part = [0, 0]

    commands = Function[]
    buttontexts = split(read(DATA_DIR*"day05.txt", String), r"[\s\[\]]+", keepempty = false)
    for s in buttontexts
        if contains(s, "->")
            d1, d2 = parse.(Int, split(s, "->", keepempty = false))
            push!(commands, n -> (a = digits(n); b = replace(a, d1 => d2); evalpoly(10, b)))
        elseif s[1] == '/'
            divisor = parse(Int, s[2:end])
            push!(commands, n -> n ÷ divisor)
        elseif s[1] == '*'
            multiplier = parse(Int, s[2:end])
            push!(commands, n -> n * multiplier)
        elseif s == "oct"
            push!(commands, n -> parse(Int, string(n, base = 8)))
        elseif s == "bksp"
            push!(commands, n -> n ÷ 10)
        else
            k = parse(Int, s)
            push!(commands, n -> 10 * n + k)
        end
    end
    part1values = [0]
    numcount = 1
    for cycle in 1:1000
        newvalues = copy(part1values)
        for val in part1values
            for command in commands
                newval = command(val)
                newval < 10000 && push!(newvalues, newval)
            end
        end
        part1values = unique!(newvalues)
        cycle == 3 && (part[1] = sum(part1values))
        newcount = length(part1values)
        if newcount == numcount
            part[2] = sum(part1values)
            break
        end
        numcount = newcount
    end


    return part # [21665, 40020712]
end

@show day04()

@btime day04()
