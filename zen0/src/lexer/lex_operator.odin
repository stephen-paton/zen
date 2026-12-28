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

    kind = operator_kind(lexer.src[start:lexer.pos])

    return
}
