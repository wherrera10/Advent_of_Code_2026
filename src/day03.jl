using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

function day03()
    part = [0, 0]
    forestmap = map(x -> x == '#', stack(readlines(DATA_DIR*"day03.txt"), dims = 1))
    nrows, ncols = size(forestmap)
    # pairwise comparison of trees to count squares
    trees = [(r, c) for r in 1:nrows for c in 1:ncols if forestmap[r, c]]

    for k in eachindex(trees)
        r, c = trees[k]
        # Skip if the current tree is on the last row or column
        r == nrows && continue
        c == ncols && continue
        for l in k+1:length(trees)
            r2, c2 = trees[l]
            r2 == nrows && break
            dr, dc = r2 - r, c2 - c
            if dc > 0 && dr < c && r2 + dc <= nrows &&
               forestmap[r + dc, c - dr] && forestmap[r2 + dc, c2 - dr]
                part[1] += dr == 0 # only if no rotation delta
                part[2] += 1
            end
        end
    end
    return part # [290, 1115]
end

@show day03()

@btime day03()
