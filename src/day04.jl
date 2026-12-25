using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

""" Find the shortest repeating instructions that can generate input sequence """
function day04shortestsequence(input::AbstractString)
    seq = collect(input)
    seqlength = length(seq)
    instructions = Char[]

    all(==('?'), seq) && return 1 # if all characters '?' then shortest sequence is 1

    for len in 1:(seqlength-1)
        empty!(instructions) # re-use instructions memory within loop
        append!(instructions, @view seq[1:len])
        found = true

        for i in 1:(seqlength-len)
            instructionchar = seq[len+i] # start with second char looking for duplicates
            pos = mod1(i, len) # cycle instructions characters starting with first char
            barcodechar = instructions[pos]

            if instructionchar == '?'
                continue
            elseif barcodechar == '?'
                instructions[pos] = instructionchar # successfully found first option to fill
            elseif instructionchar != barcodechar # match failed at position pos
                found = false
                break
            end
        end

        found && return len
    end

    return seqlength # default to the full length if no shorter instructions is found
end

function day04()
    part = [0, 0]
    inputtext = read(DATA_DIR*"day04.txt", String) |> strip
    barcodes = split(inputtext, "\n")
    bigbarcode = replace(inputtext, r"\s" => "")
    part[1] = sum(day04shortestsequence(seq) for seq in barcodes)
    part[2] = day04shortestsequence(bigbarcode)
    return part # [7874, 1772]
end

@show day04()

@btime day04()
