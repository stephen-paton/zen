package zen0__driver

import "../shared"

// Finds the byte offset each line of `src` starts at, in order (owned by the caller)
//
// The first line starts at `0`, and each `\n` starts another, so a `\r\n` ends one line and a trailing `\n` starts an
// empty last line
find_line_starts :: proc(src: string) -> (line_starts: [dynamic]shared.ByteOffset) {
    append(&line_starts, 0)

    for i in 0..<len(src) {
        if src[i] == '\n' { append(&line_starts, shared.ByteOffset(i + 1)) }
    }

    return
}
