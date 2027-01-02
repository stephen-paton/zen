package zen0__parser

import "../shared"

// Finds the significant tokens (those that the parser sees) - in order - and - for those with them - matches each
// opener to its closer
//
// Returns:
// - `significant_token_indices` - the token index of each significant token
// - `matched_delimiter_indices` - for each significant token, the position of its closer if it is an opener, or of its
//   opener if it is a closer (`SIGNIFICANT_TOKEN_INDEX_NONE` if neither)
// - `implicit_region_ends` - for each significant token, the position where indentation ends the region it opens
//   (`SIGNIFICANT_TOKEN_INDEX_NONE` if it isn't such an opener)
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
        pre_pass := PrePass {
            token_list = token_list,
            is_guided = is_guided,
            is_match_consistent_with_indentation = is_match_consistent_with_indentation,
            previous = ._EOF,
            is_line_start = true,
        }
        defer delete_enclosure_stack(&pre_pass.enclosing)

        for i := 0; i < len(token_list); i += 1 {
            kind := token_list[i].kind

            if is_trivia(kind) { continue }

            if kind == ._Keyword_Raw && !is_raw_before_string(token_list, shared.TokenIndex(i)) { continue }

            if kind == ._Newline {
                // an interpolation always ends with its line
                end_interpolations(&pre_pass.enclosing)

                end := find_newline_run_end(token_list, shared.TokenIndex(i))

                if !is_line_continued(&pre_pass, shared.TokenIndex(i), end) { record_line_break(&pre_pass, shared.TokenIndex(i), end) }

                i = int(end) - 1

                continue
            }

            // the enclosures a closer ends (the innermost of them, and anything left open inside it)
            closes := find_enclosures_closed_by(kind)

            if pre_pass.is_line_start {
                pre_pass.is_line_start = false

                // the first line has no newline before it, so its indentation is all that comes before its first token
                if len(pre_pass.significant_token_indices) == 0 { pre_pass.indent = token_list[i].start }

                if pre_pass.is_guided { end_regions_by_indentation(&pre_pass, closes) }
            }

            pos := shared.SignificantTokenIndex(len(pre_pass.significant_token_indices))

            open_enclosure(&pre_pass, kind, pos)
            record_significant_token(&pre_pass, shared.TokenIndex(i))
            match_closer(&pre_pass, closes, pos)

            pre_pass.previous = kind
        }

        significant_token_indices = pre_pass.significant_token_indices
        matched_delimiter_indices = pre_pass.matched_delimiter_indices
        implicit_region_ends = pre_pass.implicit_region_ends

        if is_guided || is_every_opener_closed(token_list, significant_token_indices[:], matched_delimiter_indices[:]) { break }

        delete(significant_token_indices)
        delete(matched_delimiter_indices)
        delete(implicit_region_ends)
    }

    return
}

// The state of one run of finding a file's significant tokens and matching its delimiters (the first run, or the
// rerun guided by indentation)
@(private="file")
PrePass :: struct {
    token_list: []shared.Token,                                       // Every token of the file
    is_guided: bool,                                                  // Whether this run is the rerun guided by indentation
    is_match_consistent_with_indentation: []bool,                     // For each opener (by token index), whether its exact match is consistent with indentation (its closer starts a line indented as deep as its line)
    enclosing: EnclosureStack,                                        // What the next token is inside, innermost last
    previous: shared.TokenKind,                                       // The kind of the last token the parser sees, not counting a newline inside a list or a group (so a `{` directly after `@block` or `@do` opens a block)
    indent: i32,                                                      // The indentation of the line the next token is on
    is_line_start: bool,                                              // Whether the next token starts its line
    line_break_pos: shared.SignificantTokenIndex,                     // The position of the first newline before the next token's line
    significant_token_indices: [dynamic]shared.TokenIndex,            // The indices of the tokens the parser sees, found so far
    matched_delimiter_indices: [dynamic]shared.SignificantTokenIndex, // For each significant token found so far, the position of its closer if it is an opener, or of its opener if it is a closer (`SIGNIFICANT_TOKEN_INDEX_NONE` if neither, or if its match isn't found yet)
    implicit_region_ends: [dynamic]shared.SignificantTokenIndex,      // For each significant token found so far, the position where indentation ends the region it opens (`SIGNIFICANT_TOKEN_INDEX_NONE` if it isn't such an opener, or isn't known to be yet)
}

// Frees everything `stack` owns
@(private="file")
delete_enclosure_stack :: proc(stack: ^EnclosureStack) {
    delete(stack.enclosures)
    delete(stack.opener_positions)
    delete(stack.opener_indents)
}

// Ends every interpolation still open, and everything opened inside the outermost one
@(private="file")
end_interpolations :: proc(stack: ^EnclosureStack) {
    if stack.enclosure_counts[._Interpolation] == 0 { return }

    // the outermost interpolation, found from the innermost end (everything above it was opened on this line, so the
    // search passes only what it closes)
    outermost := len(stack.enclosures) - 1
    interpolation_count := stack.enclosure_counts[._Interpolation]

    for {
        if stack.enclosures[outermost] == ._Interpolation { interpolation_count -= 1 }

        if interpolation_count == 0 { break }

        outermost -= 1
    }

    truncate_enclosures(stack, outermost)
}

// Finds the index just past the run of newlines starting at `start` (with any trivia among or after them, a misplaced
// `@raw` included)
@(private="file")
find_newline_run_end :: proc(token_list: []shared.Token, start: shared.TokenIndex) -> (end: shared.TokenIndex) {
    end = start + 1

    for int(end) < len(token_list) && (is_trivia(token_list[end].kind) || token_list[end].kind == ._Newline || (token_list[end].kind == ._Keyword_Raw && !is_raw_before_string(token_list, end))) { end += 1 }

    return
}

// Returns whether the line before the run of newlines from `start` to `end` is continued by the line after it
@(private="file")
is_line_continued :: proc(pre_pass: ^PrePass, start: shared.TokenIndex, end: shared.TokenIndex) -> (is: bool) {
    token_list := pre_pass.token_list

    if int(end) == len(token_list) || has_blank_line(token_list, start, end) { return }

    if !is_in_list_or_group(&pre_pass.enclosing) && token_list[end].kind in INFIX_TOKENS { return true }

    is = starts_string_line(token_list, end)

    return
}

// Records a line break at the run of newlines from `start` to `end`, with the indentation of the line after it
@(private="file")
record_line_break :: proc(pre_pass: ^PrePass, start: shared.TokenIndex, end: shared.TokenIndex) {
    token_list := pre_pass.token_list

    pre_pass.is_line_start = true
    pre_pass.line_break_pos = shared.SignificantTokenIndex(len(pre_pass.significant_token_indices))

    record_significant_token(pre_pass, start)

    // the next line's indentation is measured from the run's last newline
    last := end - 1

    for token_list[last].kind != ._Newline { last -= 1 }

    if int(end) < len(token_list) { pre_pass.indent = token_list[end].start - token_list[last + 1].start }

    // a newline inside a list or a group doesn't stop a `{` straight after `@block` or `@do` from opening a block
    if !is_in_list_or_group(&pre_pass.enclosing) { pre_pass.previous = ._Newline }
}

// Finds which enclosures a token of `kind` can close (none if it isn't a closer)
@(private="file")
find_enclosures_closed_by :: proc(kind: shared.TokenKind) -> (closes: bit_set[Enclosure]) {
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

    return
}

// Ends the delimited regions the indentation of the next token's line leaves without a closer, recording where each
// ends
@(private="file")
end_regions_by_indentation :: proc(pre_pass: ^PrePass, closes: bit_set[Enclosure]) {
    stack := &pre_pass.enclosing

    // the openers this line's indentation leaves without a closer (see `find_significant_tokens_and_match_delimiters`)
    for len(stack.enclosures) > 0 {
        innermost := len(stack.enclosures) - 1

        if stack.enclosures[innermost] == ._Interpolation || stack.opener_indents[innermost] < pre_pass.indent { break }

        if stack.opener_indents[innermost] == pre_pass.indent && stack.enclosures[innermost] in closes { break }

        if pre_pass.is_match_consistent_with_indentation[pre_pass.significant_token_indices[stack.opener_positions[innermost]]] { break }

        pre_pass.implicit_region_ends[stack.opener_positions[innermost]] = pre_pass.line_break_pos

        truncate_enclosures(stack, innermost)
    }
}

// Opens the enclosure a token of `kind` at `pos` starts, if it is an opener
@(private="file")
open_enclosure :: proc(pre_pass: ^PrePass, kind: shared.TokenKind, pos: shared.SignificantTokenIndex) {
    #partial switch kind {
        case ._Delimiter_Opener_Paren:
            push_enclosure(&pre_pass.enclosing, ._Paren, pos, pre_pass.indent)
        case ._Delimiter_Opener_Bracket:
            push_enclosure(&pre_pass.enclosing, ._Bracket, pos, pre_pass.indent)
        case ._Delimiter_Opener_Brace:
            is_block := pre_pass.previous == ._Keyword_Block || pre_pass.previous == ._Keyword_Do

            if is_block { push_enclosure(&pre_pass.enclosing, ._Brace_Block, pos, pre_pass.indent) }
            else { push_enclosure(&pre_pass.enclosing, ._Brace_Literal, pos, pre_pass.indent) }
        case ._Interpolation_Opener:
            push_enclosure(&pre_pass.enclosing, ._Interpolation, pos, pre_pass.indent)
    }
}

// Records the token at `index` as significant, with no matched delimiter or implicit region end yet
@(private="file")
record_significant_token :: proc(pre_pass: ^PrePass, index: shared.TokenIndex) {
    append(&pre_pass.significant_token_indices, index)
    append(&pre_pass.matched_delimiter_indices, SIGNIFICANT_TOKEN_INDEX_NONE)
    append(&pre_pass.implicit_region_ends, SIGNIFICANT_TOKEN_INDEX_NONE)
}

// Matches the token at `pos` to the innermost opener still open of the enclosures in `closes`, if any, closing anything
// left open inside it
@(private="file")
match_closer :: proc(pre_pass: ^PrePass, closes: bit_set[Enclosure], pos: shared.SignificantTokenIndex) {
    stack := &pre_pass.enclosing

    // a closer with nothing of its kind open closes nothing (so the stack isn't searched)
    is_closing := false

    for enclosure in closes {
        if stack.enclosure_counts[enclosure] > 0 { is_closing = true }
    }

    if !is_closing { return }

    #reverse for enclosure, j in stack.enclosures {
        if enclosure in closes {
            opener_pos := stack.opener_positions[j]

            pre_pass.matched_delimiter_indices[opener_pos] = pos
            pre_pass.matched_delimiter_indices[pos] = opener_pos

            is_closer_line_start := pre_pass.token_list[pre_pass.significant_token_indices[pos - 1]].kind == ._Newline

            if !pre_pass.is_guided && is_closer_line_start && stack.opener_indents[j] == pre_pass.indent { pre_pass.is_match_consistent_with_indentation[pre_pass.significant_token_indices[opener_pos]] = true }

            truncate_enclosures(stack, j)

            return
        }
    }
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

// What a token is inside, innermost last, with the opener of each
@(private="file")
EnclosureStack :: struct {
    enclosures: [dynamic]Enclosure,                          // The enclosures a token is inside, innermost last
    opener_positions: [dynamic]shared.SignificantTokenIndex, // The position of the opener of each of `enclosures`
    opener_indents: [dynamic]i32,                            // The indentation of the line of the opener of each of `enclosures`
    enclosure_counts: [Enclosure]int,                        // How many of each enclosure `enclosures` holds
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

// Truncates the stack to its first `length` enclosures, with the position and line indentation of each one's opener
// (subtracting those removed from `enclosure_counts`)
@(private="file")
truncate_enclosures :: proc(stack: ^EnclosureStack, length: int) {
    for enclosure in stack.enclosures[length:] { stack.enclosure_counts[enclosure] -= 1 }

    resize(&stack.enclosures, length)
    resize(&stack.opener_positions, length)
    resize(&stack.opener_indents, length)
}

// Pushes an enclosure onto the stack, with the position and line indentation of its opener (counting it in
// `enclosure_counts`)
@(private="file")
push_enclosure :: proc(stack: ^EnclosureStack, enclosure: Enclosure, opener_pos: shared.SignificantTokenIndex, opener_indent: i32) {
    append(&stack.enclosures, enclosure)
    append(&stack.opener_positions, opener_pos)
    append(&stack.opener_indents, opener_indent)

    stack.enclosure_counts[enclosure] += 1
}

// Returns whether the innermost enclosure on `stack` is a list or a group (`( )`, `[ ]` or a brace literal)
@(private="file")
is_in_list_or_group :: proc(stack: ^EnclosureStack) -> (is: bool) {
    ensure(stack.enclosure_counts[._Interpolation] == 0, "an interpolation is still open at a newline")

    is = len(stack.enclosures) > 0 && stack.enclosures[len(stack.enclosures) - 1] != ._Brace_Block

    return
}

// Returns whether a `|"` line starts at `index` (its `|"`, or a `@raw` directly before it)
@(private="file")
starts_string_line :: proc(token_list: []shared.Token, index: shared.TokenIndex) -> (is: bool) {
    next := index

    if token_list[next].kind == ._Keyword_Raw {
        next += 1

        for token_list[next].kind == ._Whitespace { next += 1 }
    }

    is = token_list[next].kind == ._String_Line

    return
}
