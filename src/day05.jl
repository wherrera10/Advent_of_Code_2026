using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"


function day05()
    part = [0, 0]
    matchdigits, replacedigits, divs, muls = Int[], Int[], Int[], Int[]
    appends, octs, bksp = Int[], Int[], Int[]

    buttontexts = split(read(DATA_DIR*"day05.txt", String), r"[\s\[\]]+", keepempty = false)

    for s in buttontexts
        if contains(s, "->")
            d1, d2 = parse(Int, s[1:1]), parse(Int, s[4:end]) # assuming the format is "x->y"
            push!(matchdigits, d1)
            push!(replacedigits, d2)
        elseif s[1] == '/'
            push!(divs, parse(Int, s[2:end]))
        elseif s[1] == '*'
            push!(muls, parse(Int, s[2:end]))
        elseif s == "oct"
            push!(octs, 1)
        elseif s == "bksp"
            push!(bksp, 1)
        else
            k = parse(Int, s)
            push!(appends, k)
        end
    end

    values = [0]
    numcount = 1

    for cycle in 1:100
        newvalues = copy(values)

        for val in values
            for (m, r) in zip(matchdigits, replacedigits)
                arr = replace(digits(val), m => r)
                n = evalpoly(10, arr)
                n < 10000 && push!(newvalues, n)
            end
            for d in divs
                n = val ÷ d
                n < 10000 && push!(newvalues, n)
            end
            for m in muls
                n = val * m
                n < 10000 && push!(newvalues, n)
            end
            for a in appends
                n = 10 * val + a
                n < 10000 && push!(newvalues, n)
            end
            for _ in octs
                n = parse(Int, string(val, base = 8))
                n < 10000 && push!(newvalues, n)
            end
            for _ in bksp
                n = val ÷ 10
                n < 10000 && push!(newvalues, n)
            end
        end

        values = unique!(newvalues)
        if cycle == 3
            part[1] = sum(values)
        end
        newcount = length(values)
        if newcount == numcount
            part[2] = sum(values)
            break
        end
        numcount = newcount
    end

    return part # [21665, 40020712]
end

@show day05()

@btime day05()
