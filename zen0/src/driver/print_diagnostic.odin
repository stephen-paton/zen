package zen0__driver

import "core:fmt"
import "core:io"

import "../shared"

// Prints `diagnostic` to `writer` as an error at the line and column it points at, then its source line and a caret
// line under it
//
// Columns count Unicode characters from 1, with a tab as one
//
// The `~` marks run under the rest of the token the diagnostic points at (a newline or the end of the file gets a lone
// `^`)
print_diagnostic :: proc(writer: io.Writer, source_file: SourceFile, diagnostic: shared.Diagnostic) {
    src := source_file.src
    token_index := shared.get_diagnostic_token_index(diagnostic)
    pos := int(shared.get_diagnostic_pos(diagnostic, source_file.token_list))

    line, column := find_line_and_column(source_file, shared.ByteOffset(pos))

    message := shared.format_diagnostic_message(diagnostic, src, source_file.token_list)
    defer delete(message)

    fmt.wprintf(writer, "%s:%d:%d: error: %s\n", source_file.path, line, column, message, flush = false)

    token_end := len(src)

    if int(token_index) + 1 < len(source_file.token_list) { token_end = int(source_file.token_list[token_index + 1].start) }

    print_source_line_and_caret_line(writer, source_file, line, pos, token_end)
}
