package zen0__driver

import "core:fmt"
import "core:io"
import "core:unicode/utf8"

import "../shared"

// Prints `diagnostic` to `writer` as an error at the line and column it points at, then its source line and a caret
// line under it
//
// Columns count Unicode characters from 1, with a tab as one
//
// The caret line puts `^` where the diagnostic points and `~` under the rest of its token (a newline or the end of the
// file gets a lone `^`), copying the source line's tabs so the marks line up
print_diagnostic :: proc(writer: io.Writer, source_file: SourceFile, diagnostic: shared.Diagnostic) {
    src := source_file.src
    token_index := shared.diagnostic_token_index(diagnostic)
    pos := int(shared.diagnostic_pos(diagnostic, source_file.token_list))

    line, column := find_line_and_column(source_file, shared.ByteOffset(pos))

    message := shared.diagnostic_message(diagnostic, src, source_file.token_list)
    defer delete(message)

    fmt.wprintf(writer, "%s:%d:%d: error: %s\n", source_file.path, line, column, message, flush = false)

    // the line without its `\n` (or `\r\n`)
    line_start := int(source_file.line_starts[line - 1])
    line_end := line < len(source_file.line_starts) ? int(source_file.line_starts[line]) - 1 : len(src)

    if line_end > line_start && src[line_end - 1] == '\r' { line_end -= 1 }

    fmt.wprintf(writer, "    %s\n    ", src[line_start:line_end], flush = false)

    for char in src[line_start:pos] { io.write_byte(writer, char == '\t' ? '\t' : ' ') }

    io.write_byte(writer, '^')

    // the rest of the token, as far as the end of the line
    token_end := len(src)

    if int(token_index) + 1 < len(source_file.token_list) { token_end = int(source_file.token_list[token_index + 1].start) }

    rest_end := min(token_end, line_end)

    if pos < rest_end {
        _, char_size := utf8.decode_rune_in_string(src[pos:])

        for char in src[pos + char_size:rest_end] { io.write_byte(writer, char == '\t' ? '\t' : '~') }
    }

    io.write_byte(writer, '\n')
}
