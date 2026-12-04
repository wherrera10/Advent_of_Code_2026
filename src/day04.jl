using BenchmarkTools

const DATA_DIR = "/users/wherr/Documents/Julia Programs/aoc_2026/data/"

function day04processbarcode(barcode)
    charsneeded = 0
    for modp in eachindex(barcode)
        groups = [zeros(Int, 6) for _ in 1:modp]
        for i in eachindex(barcode)
            if barcode[i] != 0x00
                groups[mod1(i, modp)][barcode[i]] = 1
            end
        end
        if all(sum(g) <= 1 for g in groups)
            charsneeded += modp
            break
        end
    end
    return charsneeded
end

function day04()
	part = [0, 0]
    inputtext = read(DATA_DIR*"day04.txt", String) |> strip
    inputchars = collect(inputtext)

    # map to compact UInt8 so we can use smaller group arrays in day04processbarcode
    for (i, c) in enumerate(inputtext)
        if c == '?'
            inputchars[i] = '\x00'
        elseif c == 'b'
            inputchars[i] = '\x01'
        elseif c == 'g'
            inputchars[i] = '\x02'
        elseif c == 'o'
            inputchars[i] = '\x03'
        elseif c == 'r'
            inputchars[i] = '\x04'
        elseif c == 'v'
            inputchars[i] = '\x05'
        elseif c == 'y'
            inputchars[i] = '\x06'
        end
    end

    lines = String(inputchars)
	barcodes = Vector{UInt8}.(split(lines, "\n"))

    bigbarcode = Vector{UInt8}(replace(lines, r"\s" => ""))

    part[1] = sum(day04processbarcode(barcode) for barcode in barcodes)
    part[2] = day04processbarcode(bigbarcode)
	return part # [7874, 1772]
end

@show day04()

@btime day04()
