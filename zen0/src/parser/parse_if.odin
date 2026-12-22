package zen0__parser

// Parses an `@if` chain (`@if c @do { ... }`, then any number of `@elif c @do { ... }`, then an optional
// `@else @do { ... }`)
//
// Newlines before an `@elif` or `@else` mean nothing (neither can begin a line of its own)
parse_if :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    conditional := start(parser)

    parse_if_branch(parser)

    for {
        offset := 0

        for peek(parser, offset) == ._Newline { offset += 1 }

        next := peek(parser, offset)

        if next != ._Keyword_Elif && next != ._Keyword_Else { break }

        skip_newlines(parser)
        parse_if_branch(parser)

        if next == ._Keyword_Else { break }
    }

    completed = complete(parser, conditional, ._If)

    return
}
