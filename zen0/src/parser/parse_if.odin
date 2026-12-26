package zen0__parser

// Parses an `@if` chain (`@if c @do { ... }`, then any number of `@elif c @do { ... }`, then an optional
// `@else @do { ... }`), with any label before it (`$_name @if c @do { ... }`, one label for the whole chain)
//
// Newlines before an `@elif` or `@else` mean nothing (neither can begin a line of its own), unless a blank line lies
// among them, which ends the chain
parse_if :: proc(parser: ^Parser) -> (completed: CompletedMarker) {
    conditional := start(parser)

    if at(parser, ._Comptime_Label) { parse_label_declared(parser) }

    parse_if_branch(parser)

    for {
        offset := 0

        for peek(parser, offset) == ._Newline { offset += 1 }

        next := peek(parser, offset)

        if next != ._Keyword_Elif && next != ._Keyword_Else { break }

        if is_blank_line_ahead(parser, offset) { break }

        skip_newlines(parser)
        parse_if_branch(parser)

        if next == ._Keyword_Else { break }
    }

    completed = complete(parser, conditional, ._If)

    return
}
