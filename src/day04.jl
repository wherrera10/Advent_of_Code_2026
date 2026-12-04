using BenchmarkTools

const DATA_DIR = "~/aoc_2026/data/"

"""
Find the shortest repeating program that can generate `barcode`,
where '?' represents an unknown character that can match anything.
"""
function day04shortestprogram(barcode::AbstractString)
    chars = collect(barcode)
    barcodelength = length(chars)
    buf = Char[]

    all(==('?'), chars) && return 1

function day04shortestprogram(barcode::AbstractString)
    chars = collect(barcode)
    barcodelength = length(chars)
    buf = Char[]

    all(==('?'), chars) && return 1

    for len in 1:(barcodelength-1)
        empty!(buf)
        append!(buf, @view chars[1:len])

        validsequence = true

        for idx in 1:(barcodelength-len)
            target = chars[len+idx]
            pos = mod1(idx, len)
            barcodechar = buf[pos]

            if target == '?'
                continue
            elseif barcodechar == '?'
                buf[pos] = target
            elseif target != barcodechar # match failed at position pos
                validsequence = false
                break
            end
        end

        validsequence && return len
    end

    return barcodelength
end

    return barcodelength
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
