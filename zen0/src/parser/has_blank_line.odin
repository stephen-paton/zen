package zen0__parser

import "../shared"

// Returns whether a blank line (one holding nothing but whitespace) lies between `start` and `end` in `token_list`
//
// A line holding a comment is not blank
has_blank_line :: proc(token_list: []shared.Token, start: shared.TokenIndex, end: shared.TokenIndex) -> (has: bool) {
    // whether the line being read has held only whitespace since its newline (false until a newline is reached)
    is_blank := false

    for i in start..<end {
        #partial switch token_list[i].kind {
            case ._Newline:
                if is_blank { return true }

                is_blank = true
            case ._Whitespace:
            case:
                is_blank = false
        }
    }

    return
}
