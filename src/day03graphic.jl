using Luxor

const DATA_DIR = "~/aoc_2026/data/"

""" Do the AOC Day 3 tasks, but we only keep track of square positions, no counts """
function findsquares()
    forestmap = map(x -> x == '#', stack(readlines(DATA_DIR*"day03.txt"), dims = 1))
    nrows, ncols = size(forestmap)
    # just look at the trees, don't bother with empty spaces
    trees = [(r, c) for r in 1:nrows for c in 1:ncols if forestmap[r, c]]
    # Store found squares with their frame of discovery
    squares = Tuple{Int, Int, Int, Int, Int}[]  # (r, c, r2, c2, frame_found)
    frame = 0
    for (k, tree) in enumerate(trees)
        r, c = tree
        # Skip if the current tree is on the last row or column
        r == nrows && continue
        c == ncols && continue
        for l in (k+1):length(trees)
            r2, c2 = trees[l] # this is the next tree to compare with the current one
            r2 == nrows && break
            dr, dc = r2 - r, c2 - c
            if dc > 0 && dr < c && r2 + dc <= nrows &&
               forestmap[r+dc, c-dr] && forestmap[r2+dc, c2-dr]
                frame += 1
                push!(squares, (r, c, r2, c2, frame))
            end
        end
    end

    return trees, squares, nrows, ncols
end

""" Draw simple Christmas tree shape """
function drawtree(pt; size = 8)
    tree_points = [
        pt + (0, -size),          # Top point
        pt + (-size/2, size/3),   # Bottom left
        pt + (size/2, size/3),    # Bottom right
    ]
    poly(tree_points, :fill)
end

""" Create the day 3 animation """
function day3animation()
    trees, squares, nrows, ncols = findsquares() # load the AOC task results

    # Calculate scale
    target_size = 1200
    scale = target_size / max(nrows, ncols)
    img_size = Int(ceil(max(nrows, ncols) * scale)) + 20
    display_frames = 30                                   # how long each square stays visible
    max_frames = squares[end][5] + display_frames + 50    # last square + display time + buffer
    gifpathname = DATA_DIR * "day03_animation.gif"

    # reset center to top left so AOC algorithm's original (x, y) = (c, r) * scale coordinates work
    topleft!() = setmatrix([1, 0, 0, 1, 0, 0])

    """ Make a white background for the scene with contrast for green trees """
    function backdrop(scene, framenumber)
        topleft!()
        background("white")
        sethue("darkgreen")
        setopacity(0.6)
        for (r, c) in trees
            drawtree(Point(c * scale - scale/2, r * scale - scale/2), size = max(8, scale))
        end
        setopacity(1.0)    end

    """ Frame creation function: each square found is visible for `display_frames` frames """
    function frame(scene, framenumber)
        topleft!()
        setline(2)
        setlinejoin("miter")
        topt(r, c) = Point(c * scale - scale/2, r * scale - scale/2)

        # Count squares found up to this frame
        upright_count = 0  # Same-row squares (red)
        total_count = 0

        for (r, c, r2, c2, frame_found) in squares
            if framenumber >= frame_found && framenumber < frame_found + display_frames
                dr, dc = r2 - r, c2 - c
                # draw square: A -> B -> C -> D, then close back to A
                sethue(r == r2 ? "red" : "lightgreen")
                poly([topt(r, c),
                        topt(r2, c2),
                        topt(r2 + dc, c2 - dr),
                        topt(r + dc, c - dr)], :stroke, close = true)
            end
            # Count squares that have been discovered by this frame
            if frame_found <= framenumber
                total_count += 1
                if r == r2
                    upright_count += 1
                end
            end
        end

        # Draw score at bottom
        sethue("black")
        fontsize(32)
        fontface("monospace")
        score_y = img_size - 20
        textcentred("Part 1: $upright_count  |  Part 2: $total_count", img_size/2, score_y)
    end

    # The movie (animated GIF here)
    movie = Movie(img_size, img_size, "day03_animation")
    animate(movie,
        [Scene(movie, backdrop, 1:max_frames),
            Scene(movie, frame, 1:max_frames)],
        creategif = true,
        framerate = 25,          # equivalent to `convert -delay 4`
        pathname  = gifpathname)

    println("Found $(length(squares)) squares in $max_frames frames")
    println("Animation saved to: $gifpathname")
end

day3animation()
