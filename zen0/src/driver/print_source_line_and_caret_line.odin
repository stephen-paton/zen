package zen0__driver

import "core:io"
import "core:unicode/utf8"

// Prints line `line` of `source_file` to `writer`, then a caret line under it
//
// The caret line puts `^` at `pos` and `~` under the rest up to `marks_end` (cut off at the end of the line), copying
// the source line's tabs so the marks line up
//
// Each byte that isn't part of a valid character is printed as `�`
//
// Each control character other than a tab is printed as its control picture (`␛` for ESC)
//
// `pos` must be on `line`
print_source_line_and_caret_line :: proc(writer: io.Writer, source_file: SourceFile, line: int, pos: int, marks_end: int) {
    src := source_file.src

    // the line without its `\n` (or `\r\n`)
    line_start := int(source_file.line_starts[line - 1])
    line_end := line < len(source_file.line_starts) ? int(source_file.line_starts[line]) - 1 : len(src)

    if line_end > line_start && src[line_end - 1] == '\r' { line_end -= 1 }

    assert(line_start <= pos && pos <= line_end, "pos isn't on line")

    io.write_string(writer, "    ")

    run_start := line_start

    for char_pos := line_start; char_pos < line_end; {
        char, char_size := utf8.decode_rune_in_string(src[char_pos:line_end])

        if char == utf8.RUNE_ERROR || (char < ' ' && char != '\t') || char == '\x7f' {
            io.write_string(writer, src[run_start:char_pos])
            io.write_rune(writer, char == utf8.RUNE_ERROR ? utf8.RUNE_ERROR : char == '\x7f' ? '␡' : '␀' + char)

            run_start = char_pos + char_size
        }

        char_pos += char_size
    }

    io.write_string(writer, src[run_start:line_end])
    io.write_string(writer, "\n    ")

    for char in src[line_start:pos] { io.write_byte(writer, char == '\t' ? '\t' : ' ') }

    io.write_byte(writer, '^')

    rest_end := min(marks_end, line_end)

    if pos < rest_end {
        _, char_size := utf8.decode_rune_in_string(src[pos:])

        for char in src[pos + char_size:rest_end] { io.write_byte(writer, char == '\t' ? '\t' : '~') }
    }

    io.write_byte(writer, '\n')
}
