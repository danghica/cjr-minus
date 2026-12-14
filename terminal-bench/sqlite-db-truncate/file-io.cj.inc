
func u16(page: Array<UInt8>, offset: Int64): Int64 {
    Int64(page[offset]) * 256 + Int64(page[offset + 1])
}

main(): Unit {
    let page = File.readFrom("trunc.db")
    if (page.size < 8 || page[0] != 13) {
        throw IllegalArgumentException("Expected a surviving SQLite table leaf page")
    }
    let count = u16(page, 3)
    let endPointers = 8 + 2 * count
    if (endPointers > page.size) {
        throw IllegalArgumentException("Truncated leaf cell pointer table")
    }
    for (i in 0..count) {
        let offset = u16(page, 8 + 2 * i)
        if (offset < endPointers || offset + 6 > page.size) {
            continue
        }
        let cell = CellHeader(page.size - offset, Int64(page[offset]), Int64(page[offset + 1]),
            Int64(page[offset + 2]), Int64(page[offset + 3]), Int64(page[offset + 4]), Int64(page[offset + 5]))
        let length = validatedWordLength(cell)
        if (length >= 0) {
            print("${cell.numberSerial},${length}")
            for (j in (offset + 6)..(offset + 2 + cell.payload)) {
                print(",${page[j]}")
            }
            println()
        }
    }
}
