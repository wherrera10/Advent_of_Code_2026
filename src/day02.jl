using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

function day02()
    part = [0, 0]
    colorcodes = collect("roygbvroygbv")
    program = strip(read(DATA_DIR*"day02.txt", String))
    nr, no, ny, ng, nb, nv = 0, 0, 0, 0, 0, 0
    idx = 1
    part[1] = 0

    for ch in program
        if ch == 'r'
            nr += 1
        elseif ch == 'o'
            no += 1
        elseif ch == 'y'
            ny += 1
        elseif ch == 'g'
            ng += 1
        elseif ch == 'b'
            nb += 1
        elseif ch == 'v'
            nv += 1
        end
        newidx = findfirst(==(ch), @view colorcodes[idx+1:end])
        part[1] += newidx
        idx = mod1(idx + newidx, 6)
    end

    part[2] = 6(nr + no + ny + ng + nb + nv) - something(findlast(!iszero, (nv, nb, ng, ny, no), 0))
    return part # [3798, 6313]
end

@show day02() # [3798, 6313]

@btime day02()
