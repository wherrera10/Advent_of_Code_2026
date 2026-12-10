using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

const day09surround = ((-1, 0), (1, 0), (0, -1), (0, 1))

#NB: This takes over 20 seconds, so will certainly be replaced with a millisecond version once I write one :)

function day09neighbors(mat, r, c)
    obstructioncount, damagecount = 0, 0
    for (i, (dr, dc)) in enumerate(day09surround)
        rn, cn = r + dr, c + dc
        if mat[rn, cn] == '.'
            damagecount += 1
        else
            i == 1 && mat[rn, cn] in ['#', '-', 'L', 'J'] && (obstructioncount += 1)
            i == 2 && mat[rn, cn] in ['#', '-', 'F', '7'] && (obstructioncount += 1)
            i == 3 && mat[rn, cn] in ['#', '|', '7', 'J'] && (obstructioncount += 1)
            i == 4 && mat[rn, cn] in ['#', '|', 'F', 'L'] && (obstructioncount += 1)
        end
    end
    return obstructioncount, damagecount
end

function day09()
    """ returns true if wiring can connect in that direction """
    function linkable(pipetype, direction)
        if pipetype == '|'
            return direction in [:up, :down]
        elseif pipetype == '-'
            return direction in [:left, :right]
        elseif pipetype == 'F'
            return direction in [:down, :right]
        elseif pipetype == '7'
            return direction in [:down, :left]
        elseif pipetype == 'L'
            return direction in [:up, :right]
        elseif pipetype == 'J'
            return direction in [:up, :left]
        elseif pipetype == '#'
            return false
        elseif pipetype == '.'
            return true
        end
        return false
    end

    """ deduce valid pipe candidates for a given tile based on its neighbors """
    function candeduce(board, r, c, candidates)
        above, below, left, right = board[r-1, c], board[r+1, c], board[r, c-1], board[r, c+1]
        result = Char[]

        for pipe in candidates
            valid = true
            if linkable(pipe, :up)
                if !linkable(above, :down)
                    valid = false
                end
            else
                if above != '#' && above != '.' && linkable(above, :down)
                    valid = false
                end
            end
            if valid && linkable(pipe, :down)
                if !linkable(below, :up)
                    valid = false
                end
            elseif valid && below != '#' && below != '.' && linkable(below, :up)
                valid = false
            end
            if valid && linkable(pipe, :left)
                if !linkable(left, :right)
                    valid = false
                end
            elseif valid && left != '#' && left != '.' && linkable(left, :right)
                valid = false
            end
            if valid && linkable(pipe, :right)
                if !linkable(right, :left)
                    valid = false
                end
            elseif valid && right != '#' && right != '.' && linkable(right, :left)
                valid = false
            end
            if valid
                push!(result, pipe)
            end
        end

        return result
    end

    """ if a tile has known neighbors, verify connections work """
    function validlyconnected(board, r, c)
        tile = board[r, c]
        if tile == '#' || tile == '.'
            return true
        end
        
        connections = 0
        if linkable(tile, :up)
            if board[r-1, c] == '.'
                return true  # Unknown neighbor, can't invalidate yet
            elseif board[r-1, c] in ['|', 'F', '7']
                connections += 1
            else
                return false  # Need connection but can't get it
            end
        else
            if board[r-1, c] != '#' && board[r-1, c] != '.' && linkable(board[r-1, c], :down)
                return false
            end
        end
        
        if linkable(tile, :down)
            if board[r+1, c] == '.'
                return true
            elseif board[r+1, c] in ['|', 'L', 'J']
                connections += 1
            else
                return false
            end
        else
            if board[r+1, c] != '#' && board[r+1, c] != '.' && linkable(board[r+1, c], :up)
                return false
            end
        end
        
        if linkable(tile, :left)
            if board[r, c-1] == '.'
                return true
            elseif board[r, c-1] in ['-', 'F', 'L']
                connections += 1
            else
                return false
            end
        else
            if board[r, c-1] != '#' && board[r, c-1] != '.' && linkable(board[r, c-1], :right)
                return false
            end
        end
        
        if linkable(tile, :right)
            if board[r, c+1] == '.'
                return true
            elseif board[r, c+1] in ['-', '7', 'J']
                connections += 1
            else
                return false
            end
        else
            if board[r, c+1] != '#' && board[r, c+1] != '.' && linkable(board[r, c+1], :left)
                return false
            end
        end
        
        if connections != 2
            return false
        end

        return true
    end

    """ Check if all tiles form a single connected circuit """
    function allconnected(board)
        nrows, ncols = size(board)

        for r in 2:nrows-1
            for c in 2:ncols-1
                tile = board[r, c]
                if tile in ['|', '-', 'F', '7', 'L', 'J']
                    connections = 0
                    if linkable(tile, :up) && board[r-1, c] in ['|', 'F', '7']
                        connections += 1
                    end
                    if linkable(tile, :down) && board[r+1, c] in ['|', 'L', 'J']
                        connections += 1
                    end
                    if linkable(tile, :left) && board[r, c-1] in ['-', 'F', 'L']
                        connections += 1
                    end
                    if linkable(tile, :right) && board[r, c+1] in ['-', '7', 'J']
                        connections += 1
                    end

                    if connections != 2
                        return false
                    end
                end
            end
        end

        r, c =  2, 2 # start at upper left
        visited = falses(nrows, ncols)
        visited[findall(x -> x == '#', board)] .= true # count obstructions as visited

        while count(visited) < nrows * ncols
            # always turn to the next unvisited trace tile UP, RIGHT, DOWN , or LEFT in order
            tile = board[r, c]
            if linkable(tile, :up) && !visited[r-1, c] && board[r-1, c] in ['|', 'F', '7'] && validlyconnected(board, r-1, c)
                r -= 1
                visited[r, c] = true
            elseif linkable(tile, :right) && !visited[r, c+1] && board[r, c+1] in ['-', '7', 'J'] && validlyconnected(board, r, c+1)
                c += 1
                visited[r, c] = true
            elseif linkable(tile, :down) && !visited[r+1, c] && board[r+1, c] in ['|', 'L', 'J'] && validlyconnected(board, r+1, c)
                r += 1
                visited[r, c] = true
            elseif linkable(tile, :left) && !visited[r, c-1] && board[r, c-1] in ['-', 'F', 'L'] && validlyconnected(board, r, c-1)
                c -= 1
                visited[r, c] = true
            else
                return false
            end
        end

        return true
    end

    part = [0, 0]
    originalboard = stack(readlines(DATA_DIR*"day09.txt"), dims = 1)
	nrows, ncols = size(originalboard)
    board = vcat(permutedims(fill('#', ncols)), originalboard, permutedims(fill('#', ncols)))
    board = hcat(fill('#', nrows + 2), board, fill('#', nrows + 2))
	nrows, ncols = size(board)
    workingboard = copy(board)
    newboard = copy(board)

    for iteration in 1:1000
        changed = false
        for c in 2:ncols-1
            for r in 2:nrows-1
                if workingboard[r, c] == '.'
                    candidates = ['|', '-', 'F', '7', 'L', 'J']
                    possible = candeduce(workingboard, r, c, candidates)

                    if length(possible) == 1
                        newboard[r, c] = possible[1]
                        changed = true
                    end
                end
            end
        end
        if !changed
            break
        end
        workingboard .= newboard
    end

    traceprinttimes = Dict('|' => 2, '-' => 3, '7' => 7, 'L' => 11, 'J' => 13, 'F' => 5)

    function positionfactor(row, col)
        tilesabove = row - 1
        tilesleft = col - 1
        return 1 + tilesabove + 1000 * tilesleft
    end

    function printtime(board)
        mat = @view board[2:end-1, 2:end-1]
        nr, nc = size(mat)
        totaltime = 0

        for r in 1:nr
            for c in 1:nc
                if mat[r, c] in ['|', '-', 'L', 'J', 'F', '7']
                    basetime = traceprinttimes[mat[r, c]]
                    posfactor = positionfactor(r, c)
                    totaltime += basetime * posfactor
                end
            end
        end

        return totaltime
    end

    part[1] = printtime(workingboard)

    # To run faster, use UInt8 for some of Part 2 instead of Char
    emptytile = 0xff
    walltile = 0x00
    pipemasks = (0x05, 0x0a, 0x06, 0x0c, 0x03, 0x09) # | - F 7 L J

    mask = Matrix{UInt8}(undef, nrows, ncols)
    for c in 1:ncols, r in 1:nrows
        ch = workingboard[r, c]
        mask[r, c] = ch == '|' ? 0x05 :
                     ch == '-' ? 0x0a :
                     ch == 'F' ? 0x06 :
                     ch == '7' ? 0x0c :
                     ch == 'L' ? 0x03 :
                     ch == 'J' ? 0x09 :
                     ch == '.' ? emptytile : walltile
    end

    visited = workingboard .== '#'
    openadj = zeros(UInt8, nrows, ncols)
    unvisited = Ref(0)
    for c in 2:ncols-1, r in 2:nrows-1
        mask[r, c] == walltile && continue
        unvisited[] += 1
        n = 0
        mask[r - 1, c] != walltile && (n += 1)
        mask[r + 1, c] != walltile && (n += 1)
        mask[r, c - 1] != walltile && (n += 1)
        mask[r, c + 1] != walltile && (n += 1)
        openadj[r, c] = n
    end

    assignedtups = Tuple{Int,Int,UInt8}[]
    visitedtups = Tuple{Int,Int}[]
    degtups = Tuple{Int,Int}[]
    searchnodes = Ref(0)
    qstamp = zeros(Int32, nrows, ncols)
    qgen = Ref(Int32(0))
    propq = Vector{NTuple{2,Int16}}(undef, nrows * ncols * 4)
    bfsstamp = zeros(Int32, nrows, ncols)
    bfsgen = Ref(Int32(0))
    bfsq = Vector{NTuple{2,Int16}}(undef, nrows * ncols)
    bfsenter = Vector{UInt8}(undef, nrows * ncols)

    function dest(r, c, bit)
        if bit == 0x01
            return r - 1, c, 0x04
        elseif bit == 0x02
            return r, c + 1, 0x08
        elseif bit == 0x04
            return r + 1, c, 0x01
        else
            return r, c - 1, 0x02
        end
    end

    function exittrials(entrybit)
        if entrybit == 0x01
            return (0x04, 0x02, 0x08)
        elseif entrybit == 0x04
            return (0x01, 0x02, 0x08)
        elseif entrybit == 0x02
            return (0x08, 0x04, 0x01)
        else
            return (0x02, 0x04, 0x01)
        end
    end

    function domainok(r, c, bits)::Bool
        nb = mask[r - 1, c]
        if (bits & 0x01) != 0
            (nb == walltile || (nb != emptytile && (nb & 0x04) == 0)) && return false
        elseif nb != walltile && nb != emptytile && (nb & 0x04) != 0
            return false
        end
        nb = mask[r, c + 1]
        if (bits & 0x02) != 0
            (nb == walltile || (nb != emptytile && (nb & 0x08) == 0)) && return false
        elseif nb != walltile && nb != emptytile && (nb & 0x08) != 0
            return false
        end
        nb = mask[r + 1, c]
        if (bits & 0x04) != 0
            (nb == walltile || (nb != emptytile && (nb & 0x01) == 0)) && return false
        elseif nb != walltile && nb != emptytile && (nb & 0x01) != 0
            return false
        end
        nb = mask[r, c - 1]
        if (bits & 0x08) != 0
            (nb == walltile || (nb != emptytile && (nb & 0x02) == 0)) && return false
        elseif nb != walltile && nb != emptytile && (nb & 0x02) != 0
            return false
        end
        return true
    end

    function undo!(am, vm, dm)
        while length(assignedtups) > am
            r, c, old = pop!(assignedtups)
            mask[r, c] = old
        end
        while length(visitedtups) > vm
            r, c = pop!(visitedtups)
            visited[r, c] = false
            unvisited[] += 1
        end
        while length(degtups) > dm
            r, c = pop!(degtups)
            openadj[r, c] += 1
        end
    end

    function visit!(r, c)
        visited[r, c] = true
        unvisited[] -= 1
        push!(visitedtups, (r, c))
        if mask[r - 1, c] != walltile
            openadj[r - 1, c] -= 1
            push!(degtups, (r - 1, c))
        end
        if mask[r + 1, c] != walltile
            openadj[r + 1, c] -= 1
            push!(degtups, (r + 1, c))
        end
        if mask[r, c - 1] != walltile
            openadj[r, c - 1] -= 1
            push!(degtups, (r, c - 1))
        end
        if mask[r, c + 1] != walltile
            openadj[r, c + 1] -= 1
            push!(degtups, (r, c + 1))
        end
    end

    function assign!(r, c, bits)
        push!(assignedtups, (r, c, mask[r, c]))
        mask[r, c] = bits
    end

    function enqueueempty!(qn, r, c, gen)
        for (dr, dc) in ((-1, 0), (1, 0), (0, -1), (0, 1))
            nr, nc = r + dr, c + dc
            if mask[nr, nc] == emptytile && qstamp[nr, nc] != gen
                qstamp[nr, nc] = gen
                qn += 1
                propq[qn] = (Int16(nr), Int16(nc))
            end
        end
        return qn
    end

    function propagatefrom!(r, c)::Bool
        qgen[] += 1
        gen = qgen[]
        qn = enqueueempty!(0, r, c, gen)
        qi = 1
        while qi <= qn
            rr, cc = propq[qi]
            qi += 1
            qstamp[rr, cc] = 0
            mask[rr, cc] == emptytile || continue
            found = 0x00
            nfound = 0
            for bits in pipemasks
                if domainok(rr, cc, bits)
                    nfound += 1
                    found = bits
                    nfound > 1 && break
                end
            end
            if nfound == 0
                return false
            elseif nfound == 1
                assign!(rr, cc, found)
                qn = enqueueempty!(qn, rr, cc, gen)
            end
        end
        return true
    end

    function reachablefrom(r, c, needbit, uv)::Bool
        visited[r, c] && return false
        here = mask[r, c]
        (here != emptytile && (here & needbit) == 0) && return false
        bfsgen[] += 1
        gen = bfsgen[]
        bfsstamp[r, c] = gen
        bfsq[1] = (Int16(r), Int16(c))
        bfsenter[1] = needbit
        qn = 1
        qi = 1
        seen = 1
        while qi <= qn
            rr, cc = bfsq[qi]
            entry = bfsenter[qi]
            qi += 1
            bits = mask[rr, cc]
            if bits == emptytile
                for (dr, dc, bit, opp) in ((-1, 0, 0x01, 0x04), (0, 1, 0x02, 0x08), (1, 0, 0x04, 0x01), (0, -1, 0x08, 0x02))
                    nr, nc = rr + dr, cc + dc
                    visited[nr, nc] && continue
                    nb = mask[nr, nc]
                    nb == walltile && continue
                    bfsstamp[nr, nc] == gen && continue
                    if nb != emptytile && (nb & opp) == 0
                        continue
                    end
                    bfsstamp[nr, nc] = gen
                    seen += 1
                    qn += 1
                    bfsq[qn] = (Int16(nr), Int16(nc))
                    bfsenter[qn] = opp
                end
            else
                exitbit = bits ⊻ entry
                nr, nc, opp = dest(rr, cc, exitbit)
                visited[nr, nc] && continue
                nb = mask[nr, nc]
                (nb == walltile || bfsstamp[nr, nc] == gen) && continue
                if nb != emptytile && (nb & opp) == 0
                    continue
                end
                bfsstamp[nr, nc] = gen
                seen += 1
                qn += 1
                bfsq[qn] = (Int16(nr), Int16(nc))
                bfsenter[qn] = opp
            end
        end
        return seen == uv
    end

    function abandoned(r, c, er, ec)::Bool
        for (dr, dc) in ((-1, 0), (1, 0), (0, -1), (0, 1))
            nr, nc = r + dr, c + dc
            if (nr != er || nc != ec) && !visited[nr, nc] && mask[nr, nc] != walltile && openadj[nr, nc] == 0
                return true
            end
        end
        return false
    end

    function connectedenough(r, c, entrybit)::Bool
        exitbit = mask[r, c] ⊻ entrybit
        nr, nc, opp = dest(r, c, exitbit)
        uv = unvisited[]
        if nr == sr && nc == sc
            return uv == 0 && opp == closebit
        end
        uv == 0 && return false
        (visited[nr, nc] || mask[nr, nc] == walltile) && return false
        nb = mask[nr, nc]
        (nb != emptytile && (nb & opp) == 0) && return false
        return reachablefrom(nr, nc, opp, uv)
    end

    function extend(r, c, entrybit)::Bool
        am = length(assignedtups)
        vm = length(visitedtups)
        dm = length(degtups)
        success = false
        rr, cc, ebit = r, c, entrybit
        while true
            exitbit = mask[rr, cc] ⊻ ebit
            nr, nc, opp = dest(rr, cc, exitbit)
            if abandoned(rr, cc, nr, nc)
                break
            end
            if nr == sr && nc == sc
                success = unvisited[] == 0 && opp == closebit
                break
            end
            if visited[nr, nc] || mask[nr, nc] == walltile
                break
            end
            if mask[nr, nc] != emptytile
                if (mask[nr, nc] & opp) == 0 || !connectedenough(rr, cc, ebit)
                    break
                end
                visit!(nr, nc)
                rr, cc, ebit = nr, nc, opp
                continue
            end

            nlegal = 0
            legal1 = legal2 = legal3 = 0x00
            for xb in exittrials(opp)
                proposed = opp | xb
                domainok(nr, nc, proposed) || continue
                er, ec, eopp = dest(nr, nc, xb)
                if er == sr && ec == sc
                    (eopp == closebit && unvisited[] == 1) || continue
                elseif visited[er, ec] || mask[er, ec] == walltile
                    continue
                elseif mask[er, ec] != emptytile && (mask[er, ec] & eopp) == 0
                    continue
                end
                nlegal += 1
                if nlegal == 1
                    legal1 = proposed
                elseif nlegal == 2
                    legal2 = proposed
                else
                    legal3 = proposed
                end
            end
            if nlegal == 0
                break
            elseif nlegal == 1
                assign!(nr, nc, legal1)
                visit!(nr, nc)
                propagatefrom!(nr, nc) || break
                connectedenough(nr, nc, opp) || break
                rr, cc, ebit = nr, nc, opp
                continue
            else
                cands = nlegal == 2 ? (legal1, legal2) : (legal1, legal2, legal3)
                for proposed in cands
                    am2 = length(assignedtups)
                    vm2 = length(visitedtups)
                    dm2 = length(degtups)
                    assign!(nr, nc, proposed)
                    visit!(nr, nc)
                    searchnodes[] += 1
                    if propagatefrom!(nr, nc) && connectedenough(nr, nc, opp) && extend(nr, nc, opp)
                        success = true
                        break
                    end
                    undo!(am2, vm2, dm2)
                end
                break
            end
        end
        success || undo!(am, vm, dm)
        return success
    end

    sr, sc = 2, 2
    startbits = mask[sr, sc]
    exitbit = 0x00
    for b in (0x01, 0x02, 0x04, 0x08)
        if (startbits & b) != 0
            exitbit = b
            break
        end
    end
    closebit = startbits ⊻ exitbit
    visit!(sr, sc)
    success = extend(sr, sc, closebit)
    if success
        finalboard = copy(workingboard)
        for c in 1:ncols, r in 1:nrows
            bits = mask[r, c]
            bits == walltile && continue
            finalboard[r, c] = bits == 0x05 ? '|' :
                               bits == 0x0a ? '-' :
                               bits == 0x06 ? 'F' :
                               bits == 0x0c ? '7' :
                               bits == 0x03 ? 'L' :
                               bits == 0x09 ? 'J' : '?'
        end
        !allconnected(finalboard) && @warn "Completed board is not a single circuit"
        part[2] = printtime(finalboard)
    else
        @warn "No solution found"
    end

    return part # [8027335701, 8736555205]
end

@show day09()

@btime day09()
