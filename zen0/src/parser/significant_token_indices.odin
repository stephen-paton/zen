package zen0__parser

import "../shared"

// Returns the indices into `token_list` of the tokens that the parser sees, in order
//
// A run of newlines (with any trivia between them) that ends where an infix token starts is treated as trivia (the line
// continues the one before it, so `total := price` then a line starting `+ tax` is one line), unless a blank line lies
// in the run (comment lines don't stop it)
//
// Inside `( )` or a brace literal (unless a block or a body, `@block { }` or `@do { }`, inside them is nearer),
// newlines are always seen, with no continuation, since only the parser knows whether they mean nothing there (inside
// a group) or end an item (inside a list)
//
// A run of newlines that ends where a `|"` line starts is treated as trivia too (the line continues the one before it,
// so a string can run across lines), unless a blank line lies in the run
//
// A `@raw` that isn't directly before a string is treated as trivia (the lexer has reported it)
significant_token_indices :: proc(token_list: []shared.Token) -> (indices: [dynamic]i32) {
    // what the next token is inside, innermost last
    enclosing: [dynamic]Enclosure
    defer delete(enclosing)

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

                    break
                }
            }

            end := i + 1

            for end < len(token_list) && (is_trivia(token_list[end].kind) || token_list[end].kind == ._Newline) { end += 1 }

            is_bracketed := len(enclosing) > 0 && enclosing[len(enclosing) - 1] != ._Brace_Block
            is_unbroken := end < len(token_list) && !has_blank_line(token_list, i, end)

            if is_unbroken && !is_bracketed && token_list[end].kind in INFIX_TOKENS {
                i = end - 1

                continue
            }

            if is_unbroken && starts_string_line(token_list, end) {
                i = end - 1

                continue
            }

            for j in i..<end {
                if token_list[j].kind == ._Newline { append(&indices, i32(j)) }
            }

            // a newline inside brackets doesn't stop a `{` straight after `@block` or `@do` from opening a block
            if !is_bracketed { previous = ._Newline }

            i = end - 1

            continue
        }

        // the enclosures a closer ends (the innermost of them, and anything left open inside it)
        closes: bit_set[Enclosure]

        #partial switch kind {
            case ._Paren_Open:
                append(&enclosing, Enclosure._Paren)
            case ._Brace_Open:
                is_block := previous == ._Keyword_Block || previous == ._Keyword_Do

                if is_block { append(&enclosing, Enclosure._Brace_Block) }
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
    _Brace_Literal, // A brace literal (`{ }` not directly after `@block` or `@do`)
    _Brace_Block,   // A block or a body (`{ }` directly after `@block` or `@do`)
    _Interpolation, // `@( )` in a string
}
