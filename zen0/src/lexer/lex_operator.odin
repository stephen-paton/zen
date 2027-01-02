package zen0__lexer

import "../shared"

// Consumes an operator (the longest one that matches), returning its kind
//
// Only `+`, `-`, `*`, `/` and their doubled forms take a `%` or `|` (a wrapping or saturating form), and a `|` that
// starts a comment, a doc comment or a string line is never part of an operator, so `a +|- b` is `+` then a comment
//
// A `-` followed by `>` is `->` (a procedure's result follows it), which takes nothing more
lex_operator :: proc(lexer: ^Lexer) -> (kind: shared.TokenKind) {
    start := lexer.pos
    char := lexer.src[lexer.pos]

    lexer.pos += 1

    if char == '-' && peek(lexer, 0) == '>' {
        lexer.pos += 1

        kind = ._Minus_GreaterThan

        return
    }

    if (char == '*' || char == '/' || char == '%') && peek(lexer, 0) == char { lexer.pos += 1 }

    if char == '+' || char == '-' || char == '*' || char == '/' {
        if peek(lexer, 0) == '%' { lexer.pos += 1 }
        else if peek(lexer, 0) == '|' && !is_pipe_form_char(peek(lexer, 1)) { lexer.pos += 1 }
    }

    if peek(lexer, 0) == '=' { lexer.pos += 1 }

    kind = get_operator_kind(lexer.src[start:lexer.pos])

    return
}

// Returns whether `char`, after a `|`, makes a comment, a doc comment or a string line (`|-`, `|^`, `|>`, `|<` or `|"`)
@(private="file")
is_pipe_form_char :: proc(char: UTF8Char) -> (is: bool) {
    is = char == '-' || char == '^' || char == '>' || char == '<' || char == '"'

    return
}

// Returns the kind of the operator `text` (which must be one of the operators `lex_operator` consumes)
//
// The operators are `_Equals` and the kinds from `_Equals_Equals` to `_Percent_Percent_Equals`
@(private="file")
get_operator_kind :: proc(text: string) -> (kind: shared.TokenKind) {
    if text == shared.TOKEN_KIND_TEXTS[._Equals].(shared.TokenKindText_Spelling).spelling {
        kind = ._Equals

        return
    }

    for candidate in shared.TokenKind._Equals_Equals..=shared.TokenKind._Percent_Percent_Equals {
        if shared.TOKEN_KIND_TEXTS[candidate].(shared.TokenKindText_Spelling).spelling == text {
            kind = candidate

            return
        }
    }

    panic("not an operator")
}
