using BenchmarkTools, OffsetArrays

const DATA_DIR = "~/aoc_2026/data/"

function day05()
    part = [0, 0]
    matchdigits, replacedigits, divs, muls, appends = Int[], Int[], Int[], Int[], Int[]
    octs, bksp = false, false

    buttontexts = split(read(DATA_DIR*"day05.txt", String), r"[\s\[\]]+", keepempty = false)

    for s in buttontexts
        if contains(s, "->")
            d1, d2 = parse(Int, s[1:1]), parse(Int, s[4:end]) # assumes the format is "x->y"
            push!(matchdigits, d1)
            push!(replacedigits, d2)
        elseif s[1] == '/'
            push!(divs, parse(Int, s[2:end]))
        elseif s[1] == '*'
            push!(muls, parse(Int, s[2:end]))
        elseif s == "oct"
            octs = true
        elseif s == "bksp"
            bksp = true
        else
            k = parse(Int, s)
            push!(appends, k)
        end
    end

    foundvalues = OffsetArray(zeros(Bool, 10000), 0:9999) # indexed by value: which values are present
    foundvalues[0] = true # initial value 0 is present
    workingvalues = copy(foundvalues) # array to track values being worked on
    newvalues = OffsetArray(zeros(Bool, 10000), 0:9999)
    numcount = 1
    digbuf = zeros(Int, 5)

    for press in 1:100
        newvalues .= false
        for val in eachindex(workingvalues)
            !workingvalues[val] && continue
            for (m, r) in zip(matchdigits, replacedigits)
                digits!(digbuf, val)
                d = @view digbuf[1:(val>999 ? 4 : val>99 ? 3 : val>9 ? 2 : 1)]
                n = evalpoly(10, replace(d, m => r))
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            for d in divs
                n = val ÷ d
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            for m in muls
                n = val * m
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            for a in appends
                n = 10 * val + a
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            if octs
                n = evalpoly(10, digits!(digbuf, val, base = 8))
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
            if bksp
                n = val ÷ 10
                n < 10000 && !foundvalues[n] && (newvalues[n] = true)
            end
        end

        foundvalues .|= newvalues
        if press == 3
            part[1] = sum(v for v in 0:999 if foundvalues[v])
        end
        newcount = count(foundvalues)
        if newcount == numcount
            part[2] = sum(v for v in eachindex(foundvalues) if foundvalues[v])
            break
        end
        numcount = newcount
        workingvalues .= newvalues
    end

    return part # [21665, 40020712]
end


@show day05()

@btime day05()
