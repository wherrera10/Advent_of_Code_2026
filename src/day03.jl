using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"


function day03()
    part = [0, 0]
    forestmap = map(x -> x == '#', stack(readlines(DATA_DIR*"day03.txt"), dims = 1))
    nrows, ncols = size(forestmap)

    """ Count the number of squares starting at position (r, c) in the matrix. """
    function day03countsquaresat(r, c)
        !forestmap[r, c] && return 0
        count = 0
        for i in 1:min(nrows, ncols)
            r2 = r + i
            r2 > nrows && break
            c2 = c + i
            c2 > ncols && break
            if forestmap[r, c2] && forestmap[r2, c] && forestmap[r2, c2]
                count += 1
            end
        end
        return count
    end


    """ Count the number of squares with rotations starting at position (r, c) in the matrix. """
    function day03countsquareswithrotations(r, c)
        !forestmap[r, c] && return 0
        count = 0
        for dr in 0:min(nrows - r, c - 1), dc in 1:min(nrows - r - dr, ncols - c)
            c3 = c + dc - dr # stepwise clockwise rotation up to 180 degrees
            c3 < 1 && continue
            if forestmap[r + dr, c + dc] &&
               forestmap[r + dr + dc, c3] &&
               forestmap[r + dc, c - dr]
                count += 1
            end
        end
        return count
    end

    for r in 1:nrows
        for c in 1:ncols
            part[1] += day03countsquaresat(r, c)
            part[2] += day03countsquareswithrotations(r, c)
        end
    end
    return part # [3798, 6313]
end

@show day03()

@btime day03()
