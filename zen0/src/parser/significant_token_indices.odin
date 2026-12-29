package zen0__parser

import "../shared"

// Returns the indices into `token_list` of the tokens that the parser sees, in order, and for each of them the position
// (an index into those indices) of the closer matching it, if it is an opener with one (or -1)
//
// A closer matches the innermost opener of its kind still open, and closes anything left open inside it, which then has
// no closer; an interpolation, and anything left open inside it, ends with its line
//
// A run of newlines (with any trivia between them) that ends where an infix token starts is treated as trivia (the line
// continues the one before it, so `total := price` then a line starting `+ tax` is one line), unless a blank line lies
// in the run (comment lines don't stop it)
//
// Inside `( )`, `[ ]` or a brace literal (unless a block or a body, `@block { }` or `@do { }`, inside them is nearer),
// newlines are always seen, with no continuation, since only the parser knows whether they mean nothing there (inside
// a group) or end a list item (inside a list)
//
// A run of newlines that ends where a `|"` line starts is treated as trivia too (the line continues the one before it,
// so a string can run across lines), unless a blank line lies in the run
//
// A `@raw` that isn't directly before a string is treated as trivia (the lexer has reported it)
significant_token_indices :: proc(token_list: []shared.Token) -> (indices: [dynamic]i32, closers: [dynamic]i32) {
    // what the next token is inside, innermost last
    enclosing: [dynamic]Enclosure
    defer delete(enclosing)

    // the position of each opener in `enclosing`
    opener_positions: [dynamic]int
    defer delete(opener_positions)

    // the kind of the last token the parser sees (so a `{` directly after `@block` or `@do` opens a block)
    previous := shared.TokenKind._EOF

    for i := 0; i < len(token_list); i += 1 {
        kind := token_list[i].kind

        if is_trivia(kind) { continue }

        if kind == ._Keyword_Raw && !is_raw_placed(token_list, i) { continue }

        if kind == ._Newline {
            // an interpolation always ends with its line
            for enclosure, j in enclosing {
                if enclosure == ._Interpolation {
                    resize(&enclosing, j)
                    resize(&opener_positions, j)

                    break
                }
            }

            end := i + 1

            for end < len(token_list) && (is_trivia(token_list[end].kind) || token_list[end].kind == ._Newline) { end += 1 }

            is_in_list_or_group := len(enclosing) > 0 && enclosing[len(enclosing) - 1] != ._Brace_Block
            is_unbroken := end < len(token_list) && !has_blank_line(token_list, i, end)

            if is_unbroken && !is_in_list_or_group && token_list[end].kind in INFIX_TOKENS {
                i = end - 1

                continue
            }

            if is_unbroken && starts_string_line(token_list, end) {
                i = end - 1

                continue
            }

            for j in i..<end {
                if token_list[j].kind == ._Newline {
                    append(&indices, i32(j))
                    append(&closers, -1)
                }
            }

            // a newline inside a list or a group doesn't stop a `{` straight after `@block` or `@do` from opening a block
            if !is_in_list_or_group { previous = ._Newline }

            i = end - 1

            continue
        }

        // the enclosures a closer ends (the innermost of them, and anything left open inside it)
        closes: bit_set[Enclosure]

        pos := len(indices)

        #partial switch kind {
            case ._Delimiter_Opener_Paren:
                append(&enclosing, Enclosure._Paren)
                append(&opener_positions, pos)
            case ._Delimiter_Opener_Bracket:
                append(&enclosing, Enclosure._Bracket)
                append(&opener_positions, pos)
            case ._Delimiter_Opener_Brace:
                is_block := previous == ._Keyword_Block || previous == ._Keyword_Do

                if is_block { append(&enclosing, Enclosure._Brace_Block) }
                else { append(&enclosing, Enclosure._Brace_Literal) }

                append(&opener_positions, pos)
            case ._Interpolation_Opener:
                append(&enclosing, Enclosure._Interpolation)
                append(&opener_positions, pos)
            case ._Delimiter_Closer_Paren:
                closes = { ._Paren }
            case ._Delimiter_Closer_Bracket:
                closes = { ._Bracket }
            case ._Delimiter_Closer_Brace:
                closes = { ._Brace_Literal, ._Brace_Block }
            case ._Interpolation_Closer:
                closes = { ._Interpolation }
        }

        append(&indices, i32(i))
        append(&closers, -1)

        #reverse for enclosure, j in enclosing {
            if enclosure in closes {
                closers[opener_positions[j]] = i32(pos)

                resize(&enclosing, j)
                resize(&opener_positions, j)

                break
            }
        }

        previous = kind
    }

    return
}

// What a token can be inside, for deciding whether a newline ends a line (the delimited regions, and interpolations
// too, which aren't delimited regions)
@(private="file")
Enclosure :: enum u8 {
    _Paren,         // `( )`
    _Bracket,       // `[ ]`
    _Brace_Literal, // A brace literal (`{ }` not directly after `@block` or `@do`)
    _Brace_Block,   // A block or a body (`{ }` directly after `@block` or `@do`)
    _Interpolation, // `@( )` in a string
}
