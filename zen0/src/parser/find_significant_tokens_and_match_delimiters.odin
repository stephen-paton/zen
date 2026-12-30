package zen0__parser

import "../shared"

// Finds the significant tokens (those that the parser sees) - in order - and - for those with them - matches each
// opener to its closer
//
// Returns:
// - `significant_token_indices` - the token index of each significant token
// - `matched_delimiter_indices` - for each significant token, the position of its closer if it is an opener, or of its
//   opener if it is a closer (`SIGNIFICANT_TOKEN_INDEX_NONE` if neither)
// - `implicit_region_ends` - for each significant token, the position where its region ends if it is an opener whose
//   region indentation ends (`SIGNIFICANT_TOKEN_INDEX_NONE` if not)
//
// A closer matches the innermost opener of its kind still open, and closes anything left open inside it, which then has
// no closer; an interpolation, and anything left open inside it, ends with its line
//
// If that leaves an opener without a closer, the matching is redone, guided by indentation (so a file whose openers all
// have closers is never affected, even with a stray closer in it). Before each line, an opener on a line indented
// deeper than it is left without a closer, and so is one on a line indented as deep, unless the line starts with its
// closer, or the opener's exact match is consistent with indentation (its closer starts a line indented as deep as its
// line). An opener left without a closer this way has its delimited region end before the newlines that end the line
// before (so a missing `}` is blamed on the opener whose lines it belongs to, and the declarations after it still
// parse)
//
// A run of newlines (with any trivia between them) that the parser sees is seen as its first newline, the rest
// treated as trivia (so the parser passes the run in one step, however long it is)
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
//
// A line's indentation is the bytes before its first token (so a tab counts as one), and a line continued by the next
// keeps it
find_significant_tokens_and_match_delimiters :: proc(token_list: []shared.Token) -> (significant_token_indices: [dynamic]shared.TokenIndex, matched_delimiter_indices: [dynamic]shared.SignificantTokenIndex, implicit_region_ends: [dynamic]shared.SignificantTokenIndex) {
    // for each opener (by token index), whether its exact match is consistent with indentation (its closer starts a
    // line indented as deep as its line)
    is_match_consistent_with_indentation := make([]bool, len(token_list))
    defer delete(is_match_consistent_with_indentation)

    for is_guided in ([]bool { false, true }) {
        clear(&significant_token_indices)
        clear(&matched_delimiter_indices)
        clear(&implicit_region_ends)

        // what the next token is inside, innermost last
        enclosing: [dynamic]Enclosure
        defer delete(enclosing)

        // the position of each opener in `enclosing`
        opener_positions: [dynamic]shared.SignificantTokenIndex
        defer delete(opener_positions)

        // the indentation of the line of each opener in `enclosing`
        opener_indents: [dynamic]i32
        defer delete(opener_indents)

        // the kind of the last token the parser sees (so a `{` directly after `@block` or `@do` opens a block)
        previous := shared.TokenKind._EOF

        // the indentation of the line the next token is on, whether it starts that line, and the position of the first
        // newline before that line
        indent := i32(0)
        is_line_start := true
        line_break_pos := shared.SignificantTokenIndex(0)

        for i := 0; i < len(token_list); i += 1 {
            kind := token_list[i].kind

            if is_trivia(kind) { continue }

            if kind == ._Keyword_Raw && !is_raw_placed(token_list, shared.TokenIndex(i)) { continue }

            if kind == ._Newline {
                // an interpolation always ends with its line
                for enclosure, j in enclosing {
                    if enclosure == ._Interpolation {
                        resize(&enclosing, j)
                        resize(&opener_positions, j)
                        resize(&opener_indents, j)

                        break
                    }
                }

                end := i + 1

                for end < len(token_list) && (is_trivia(token_list[end].kind) || token_list[end].kind == ._Newline || (token_list[end].kind == ._Keyword_Raw && !is_raw_placed(token_list, shared.TokenIndex(end)))) { end += 1 }

                is_in_list_or_group := len(enclosing) > 0 && enclosing[len(enclosing) - 1] != ._Brace_Block
                is_unbroken := end < len(token_list) && !has_blank_line(token_list, shared.TokenIndex(i), shared.TokenIndex(end))

                if is_unbroken && !is_in_list_or_group && token_list[end].kind in INFIX_TOKENS {
                    i = end - 1

                    continue
                }

                if is_unbroken && starts_string_line(token_list, shared.TokenIndex(end)) {
                    i = end - 1

                    continue
                }

                is_line_start = true
                line_break_pos = shared.SignificantTokenIndex(len(significant_token_indices))

                append(&significant_token_indices, shared.TokenIndex(i))
                append(&matched_delimiter_indices, SIGNIFICANT_TOKEN_INDEX_NONE)
                append(&implicit_region_ends, SIGNIFICANT_TOKEN_INDEX_NONE)

                // the next line's indentation is measured from the run's last newline
                last := end - 1

                for token_list[last].kind != ._Newline { last -= 1 }

                if end < len(token_list) { indent = token_list[end].start - token_list[last + 1].start }

                // a newline inside a list or a group doesn't stop a `{` straight after `@block` or `@do` from opening a
                // block
                if !is_in_list_or_group { previous = ._Newline }

                i = end - 1

                continue
            }

            // the enclosures a closer ends (the innermost of them, and anything left open inside it)
            closes: bit_set[Enclosure]

            #partial switch kind {
                case ._Delimiter_Closer_Paren:
                    closes = { ._Paren }
                case ._Delimiter_Closer_Bracket:
                    closes = { ._Bracket }
                case ._Delimiter_Closer_Brace:
                    closes = { ._Brace_Literal, ._Brace_Block }
                case ._Interpolation_Closer:
                    closes = { ._Interpolation }
            }

            if is_line_start {
                is_line_start = false

                // the first line has no newline before it, so its indentation is all that comes before its first token
                if len(significant_token_indices) == 0 { indent = token_list[i].start }

                // the openers this line's indentation leaves without a closer (see above)
                for is_guided && len(enclosing) > 0 {
                    innermost := len(enclosing) - 1

                    if enclosing[innermost] == ._Interpolation || opener_indents[innermost] < indent { break }

                    if opener_indents[innermost] == indent && enclosing[innermost] in closes { break }

                    if is_match_consistent_with_indentation[significant_token_indices[opener_positions[innermost]]] { break }

                    implicit_region_ends[opener_positions[innermost]] = line_break_pos

                    resize(&enclosing, innermost)
                    resize(&opener_positions, innermost)
                    resize(&opener_indents, innermost)
                }
            }

            pos := shared.SignificantTokenIndex(len(significant_token_indices))

            #partial switch kind {
                case ._Delimiter_Opener_Paren:
                    append(&enclosing, Enclosure._Paren)
                case ._Delimiter_Opener_Bracket:
                    append(&enclosing, Enclosure._Bracket)
                case ._Delimiter_Opener_Brace:
                    is_block := previous == ._Keyword_Block || previous == ._Keyword_Do

                    if is_block { append(&enclosing, Enclosure._Brace_Block) }
                    else { append(&enclosing, Enclosure._Brace_Literal) }
                case ._Interpolation_Opener:
                    append(&enclosing, Enclosure._Interpolation)
            }

            if len(enclosing) > len(opener_positions) {
                append(&opener_positions, pos)
                append(&opener_indents, indent)
            }

            append(&significant_token_indices, shared.TokenIndex(i))
            append(&matched_delimiter_indices, SIGNIFICANT_TOKEN_INDEX_NONE)
            append(&implicit_region_ends, SIGNIFICANT_TOKEN_INDEX_NONE)

            #reverse for enclosure, j in enclosing {
                if enclosure in closes {
                    matched_delimiter_indices[opener_positions[j]] = pos
                    matched_delimiter_indices[pos] = opener_positions[j]

                    if !is_guided && token_list[significant_token_indices[pos - 1]].kind == ._Newline && opener_indents[j] == indent { is_match_consistent_with_indentation[significant_token_indices[opener_positions[j]]] = true }

                    resize(&enclosing, j)
                    resize(&opener_positions, j)
                    resize(&opener_indents, j)

                    break
                }
            }

            previous = kind
        }

        if is_guided || is_every_opener_closed(token_list, significant_token_indices[:], matched_delimiter_indices[:]) { break }
    }

    return
}

// Returns whether every opener of a delimited region has a closer
@(private="file")
is_every_opener_closed :: proc(token_list: []shared.Token, significant_token_indices: []shared.TokenIndex, matched_delimiter_indices: []shared.SignificantTokenIndex) -> (is: bool) {
    for index, pos in significant_token_indices {
        if token_list[index].kind in DELIMITER_OPENERS && matched_delimiter_indices[pos] == SIGNIFICANT_TOKEN_INDEX_NONE { return }
    }

    is = true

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
