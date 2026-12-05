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

    foundvalues = falses(10000) # array to track which foundvalues are present
    foundvalues[1] = true # initial value 0 is present
    numcount = 1

    for press in 1:100
        newvalues = copy(foundvalues) # array to track new values found in this press

        for i in 1:10000
            !foundvalues[i] && continue
            val = i - 1
            for (m, r) in zip(matchdigits, replacedigits)
                arr = replace(digits(val), m => r)
                n = evalpoly(10, arr)
                n < 10000 && (newvalues[n+1] = true)
            end
            for d in divs
                n = val ÷ d
                n < 10000 && (newvalues[n+1] = true)
            end
            for m in muls
                n = val * m
                n < 10000 && (newvalues[n+1] = true)
            end
            for a in appends
                n = 10 * val + a
                n < 10000 && (newvalues[n+1] = true)
            end
            for _ in octs
                n = evalpoly(10, digits(val, base = 8))
                n < 10000 && (newvalues[n+1] = true)
            end
            for _ in bksp
                n = val ÷ 10
                n < 10000 && (newvalues[n+1] = true)
            end
        end

        foundvalues .|= newvalues
        if press == 3
            part[1] = sum(i -1 for i in 1:1000 if foundvalues[i])
        end
        newcount = count(foundvalues)
        if newcount == numcount
            part[2] = sum(i - 1 for i in 1:10000 if foundvalues[i])
            break
        end
        numcount = newcount
    end

    return part # [21665, 40020712]
end

@show day05()

@btime day05()


