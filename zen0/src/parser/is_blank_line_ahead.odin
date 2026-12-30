package zen0__parser

import "../shared"

// Returns whether a blank line lies within the next `count` significant tokens (a run of newlines the parser is at)
is_blank_line_ahead :: proc(parser: ^Parser, count: int) -> (is: bool) {
    if count == 0 || parser.pos + shared.SignificantTokenIndex(count) >= shared.SignificantTokenIndex(len(parser.significant_token_indices)) { return }

    start := parser.significant_token_indices[parser.pos]
    end := parser.significant_token_indices[parser.pos + shared.SignificantTokenIndex(count)]

    is = has_blank_line(parser.token_list, start, end)

    return
}
