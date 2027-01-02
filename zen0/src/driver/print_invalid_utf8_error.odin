package zen0__driver

import "core:fmt"
import "core:io"

import "../shared"

// Prints the invalid UTF-8 sequence at `pos` to `writer` as an error at its line and column, then its source line and a
// caret line under it
//
// Columns count Unicode characters from 1, with a tab as one
print_invalid_utf8_error :: proc(writer: io.Writer, source_file: SourceFile, pos: int) {
    line, column := find_line_and_column(source_file, shared.ByteOffset(pos))

    fmt.wprintf(writer, "%s:%d:%d: error: file isn't valid UTF-8 (byte 0x%02X)\n", source_file.path, line, column, source_file.src[pos], flush = false)

    print_source_line_and_caret_line(writer, source_file, line, pos, pos)
}
