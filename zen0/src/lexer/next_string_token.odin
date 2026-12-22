package zen0__lexer

import "../shared"

// Lex the next part of the string the lexer is inside of (its text, or the `"` that closes it)
//
// At the end of a line (or the file) the string ends without a token, so `ok` is false and the caller lexes on as code (an inline string reports that it has no closing `"`)
next_string_token :: proc(lexer: ^Lexer) -> (kind: shared.TokenKind, ok: bool) {
    mode := lexer.modes[len(lexer.modes) - 1].(LexerMode_String)

    if is_line_end(lexer) {
        if !mode.is_line { append(&lexer.diagnostics, shared.Diagnostic_StringUnclosed { token_index = mode.opener_index }) }

        pop(&lexer.modes)

        return
    }

    if !mode.is_line && lexer.src[lexer.pos] == '"' {
        lexer.pos += 1

        pop(&lexer.modes)

        kind = ._String_Close
        ok = true

        return
    }

    start := lexer.pos

    consume_string_text(lexer, mode)

    if !mode.is_raw { validate_string_text(lexer, start) }

    kind = ._String_Text
    ok = true

    return
}
