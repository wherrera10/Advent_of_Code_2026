using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"


function day05()
    part = [0, 0]
    match1, replace1, match2, replace2, div1, div2 = -1, -1, -1, -1, -1, -1
    mul1, mul2, append1, append2, oct1, bksp1 = -1, -1, -1, -1, -1, -1

    buttontexts = split(read(DATA_DIR*"day05.txt", String), r"[\s\[\]]+", keepempty = false)

    for s in buttontexts
        if contains(s, "->")
            d1, d2 = parse(Int, s[1:1]), parse(Int, s[4:end]) # assuming the format is "x->y"
            if match1 == -1
                match1, replace1 = d1, d2
            else
                match2, replace2 = d1, d2
            end
        elseif s[1] == '/'
            if div1 == -1
                div1 = parse(Int, s[2:end])
            else
                div2 = parse(Int, s[2:end])
            end
        elseif s[1] == '*'
            if mul1 == -1
                mul1 = parse(Int, s[2:end])
            else
                mul2 = parse(Int, s[2:end])
            end
        elseif s == "oct"
            oct1 = 1
        elseif s == "bksp"
            bksp1 = 1
        else
            k = parse(Int, s)
            if append1 == -1
                append1 = k
            else
                append2 = k
            end
        end
    end

    values = [0]
    numcount = 1

    for cycle in 1:100
        newvalues = copy(values)

        for val in values
            if match1 != -1
                arr = replace(digits(val), match1 => replace1)
                n = evalpoly(10, arr)
                n < 10000 && push!(newvalues, n)
            end
            if match2 != -1
                arr = replace(digits(val), match2 => replace2)
                n = evalpoly(10, arr)
                n < 10000 && push!(newvalues, n)
            end
            if div1 != -1
                n = val ÷ div1
                n < 10000 && push!(newvalues, n)
            end
            if div2 != -1
                n = val ÷ div2
                n < 10000 && push!(newvalues, n)
            end
            if mul1 != -1
                n = val * mul1
                n < 10000 && push!(newvalues, n)
            end
            if mul2 != -1
                n = val * mul2
                n < 10000 && push!(newvalues, n)
            end
            if append1 != -1
                n = 10 * val + append1
                n < 10000 && push!(newvalues, n)
            end
            if append2 != -1
                n = 10 * val + append2
                n < 10000 && push!(newvalues, n)
            end
            if oct1 != -1
                n = parse(Int, string(val, base = 8))
                n < 10000 && push!(newvalues, n)
            end
            if bksp1 != -1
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
