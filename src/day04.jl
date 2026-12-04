using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

"""
Find the shortest repeating program that can generate a 2026 Day 4 barcode.
Note that '?' represents an unknown character that can match anything.
"""
function day04shortestprogram(barcode::AbstractString)
    chars = collect(barcode)
    barcodelength = length(chars)
    program = Char[]

    all(==('?'), chars) && return 1

    for len in 1:(barcodelength-1)
        empty!(program)
        append!(program, @view chars[1:len])

        validprogram = true

        for i in 1:(barcodelength-len)
            programchar = chars[len+i]
            pos = mod1(i, len)
            barcodechar = program[pos]

            if programchar == '?'
                continue
            elseif barcodechar == '?'
                program[pos] = programchar
            elseif programchar != barcodechar # match failed at position pos
                validprogram = false
                break
            end
        end

        validprogram && return len
    end

    return barcodelength # default to the full length if no shorter program is found
end

function day04()
    part = [0, 0]
    inputtext = read(DATA_DIR*"day04.txt", String) |> strip
    barcodes = split(inputtext, "\n")
    bigbarcode = replace(inputtext, r"\s" => "")
    part[1] = sum(day04shortestprogram(barcode) for barcode in barcodes)
    part[2] = day04shortestprogram(bigbarcode)
    return part # [7874, 1772]
end

@show day04()

@btime day04()
