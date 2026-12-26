package zen0__parser

// Returns whether a blank line lies within the next `count` significant tokens (a run of newlines the parser is at)
is_blank_line_ahead :: proc(parser: ^Parser, count: int) -> (is: bool) {
    if count == 0 || parser.pos + count >= len(parser.significant_indices) { return }

    start := int(parser.significant_indices[parser.pos])
    end := int(parser.significant_indices[parser.pos + count])

    is = has_blank_line(parser.token_list, start, end)

    return
}
