package zen0__driver

import "core:slice"
import "core:unicode/utf8"

import "../shared"

// Finds the line and column of the byte at `pos` in `source_file`, both counted from 1
//
// Columns count Unicode characters, with a tab as one
find_line_and_column :: proc(source_file: SourceFile, pos: shared.ByteOffset) -> (line: int, column: int) {
    // where `pos` would go among the line starts, which is just after the start of its line (or at it)
    index, is_line_start := slice.binary_search(source_file.line_starts, pos)

    line = is_line_start ? index + 1 : index

    line_start := source_file.line_starts[line - 1]

    column = utf8.rune_count_in_string(source_file.src[line_start:pos]) + 1

    return
}
