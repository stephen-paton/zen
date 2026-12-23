package zen0__parser

import "../shared"

// Returns the indices into `token_list` of the tokens that the parser sees, in order
//
// A run of newlines (with any trivia between them) that ends where an infix token starts is treated as trivia (the line
// continues the one before it, so `total := price` then a line starting `+ tax` is one line)
//
// Inside `( )` or a brace literal, every newline is treated as trivia, unless a block (`@do { }`) inside them is nearer
// (where newlines end lines again), so an expression can run across lines there
//
// A run of newlines that ends where a `|"` line starts is treated as trivia too (the line continues the one before it,
// so a string can run across lines)
//
// A `@raw` that isn't directly before a string is treated as trivia (the lexer has reported it)
significant_token_indices :: proc(token_list: []shared.Token) -> (indices: [dynamic]i32) {
    // what the next token is inside, innermost last
    enclosing: [dynamic]Enclosure
    defer delete(enclosing)

    // the kind of the last token the parser sees (so a `{` directly after `@do` opens a block)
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

                    break
                }
            }

            end := i + 1

            for end < len(token_list) && (is_trivia(token_list[end].kind) || token_list[end].kind == ._Newline) { end += 1 }

            if end < len(token_list) && token_list[end].kind in INFIX_TOKENS {
                i = end - 1

                continue
            }

            if len(enclosing) > 0 && enclosing[len(enclosing) - 1] != ._Brace_Block {
                i = end - 1

                continue
            }

            if end < len(token_list) && starts_string_line(token_list, end) {
                i = end - 1

                continue
            }

            for j in i..<end {
                if token_list[j].kind == ._Newline { append(&indices, i32(j)) }
            }

            previous = ._Newline
            i = end - 1

            continue
        }

        // the enclosures a closer ends (the innermost of them, and anything left open inside it)
        closes: bit_set[Enclosure]

        #partial switch kind {
            case ._Paren_Open:
                append(&enclosing, Enclosure._Paren)
            case ._Brace_Open:
                if previous == ._Keyword_Do { append(&enclosing, Enclosure._Brace_Block) }
                else { append(&enclosing, Enclosure._Brace_Literal) }
            case ._Interpolation_Open:
                append(&enclosing, Enclosure._Interpolation)
            case ._Paren_Close:
                closes = { ._Paren }
            case ._Brace_Close:
                closes = { ._Brace_Literal, ._Brace_Block }
            case ._Interpolation_Close:
                closes = { ._Interpolation }
        }

        #reverse for enclosure, j in enclosing {
            if enclosure in closes {
                resize(&enclosing, j)

                break
            }
        }

        append(&indices, i32(i))

        previous = kind
    }

    return
}

// What a token can be inside, for deciding whether a newline ends a line
@(private="file")
Enclosure :: enum u8 {
    _Paren,         // `( )`
    _Brace_Literal, // A brace literal (`{ }` not directly after `@do`)
    _Brace_Block,   // A block (`{ }` directly after `@do`)
    _Interpolation, // `@( )` in a string
}
