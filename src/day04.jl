using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

"""
Find the shortest repeating program that can generate a 2026 Day 4 barcode.
Note that '?' represents an unknown character that can match anything.
"""
function day04shortestsequence(barcode::AbstractString)
    chars = collect(barcode)
    barcodelength = length(chars)
    instructions = Char[]

    all(==('?'), chars) && return 1

    for len in 1:(barcodelength-1)
        empty!(instructions)
        append!(instructions, @view chars[1:len])

        validsequence = true

        for i in 1:(barcodelength-len)
            instructionchar = chars[len+i]
            pos = mod1(i, len) # cycle the instructions characters
            barcodechar = instructions[pos]

            if instructionchar == '?'
                continue
            elseif barcodechar == '?'
                instructions[pos] = instructionchar
            elseif instructionchar != barcodechar # match failed at position pos
                validsequence = false
                break
            end
        end

        validsequence && return len
    end

    return barcodelength # default to the full length if no shorter instructions is found
end

function day04()
    part = [0, 0]
    inputtext = read(DATA_DIR*"day04.txt", String) |> strip
    barcodes = split(inputtext, "\n")
    bigbarcode = replace(inputtext, r"\s" => "")
    part[1] = sum(day04shortestsequence(barcode) for barcode in barcodes)
    part[2] = day04shortestsequence(bigbarcode)
    return part # [7874, 1772]
end

@show day04()

@btime day04()
