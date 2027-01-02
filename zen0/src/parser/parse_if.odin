package zen0__parser

import "../shared"

// Parses an `@if` chain (`@if c @do { ... }`, then any number of `@elif c @do { ... }`, then an optional
// `@else @do { ... }`), with any label before it (`$_name @if c @do { ... }`, one label for the whole chain)
//
// Also parses a `@while` and its tail (`@while c @do { ... }`, then the same `@elif` and `@else` arms), whose first
// arm repeats while its condition holds, and a `@for` and its tail (`@for x @in xs @do { ... }`, then the same arms),
// whose first arm repeats once for each step of its sources
//
// Newlines before an `@elif` or `@else` mean nothing (neither can begin a line of its own), unless a blank line lies
// among them, which ends the chain
parse_if :: proc(parser: ^Parser) -> (finished: FinishedMarker) {
    conditional := start_node(parser)

    if is_at(parser, ._Comptime_Label) { parse_label_declared(parser) }

    kind := shared.NodeKind._If

    if is_at(parser, ._Keyword_While) { kind = ._Loop_While }

    if is_at(parser, ._Keyword_For) {
        kind = ._Loop_For

        parse_for_branch(parser)
    }
    else { parse_if_branch(parser) }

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

    finished = finish_node(parser, conditional, kind)

    return
}
