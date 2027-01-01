package zen0__driver

import "../shared"

// A source file and what's needed to point into it (views of storage owned elsewhere)
SourceFile :: struct {
    path: string,                     // The file's path (exactly as given)
    src: string,                      // The file's text
    token_list: []shared.Token,       // Every token of `src`
    line_starts: []shared.ByteOffset, // The byte offset each line of `src` starts at (see `find_line_starts`)
}
