package zen0__lexer

import "../shared"

// Lexes the next part of the string the lexer is inside of (its text, a `@(` that opens an interpolation, or the `"`
// that closes it)
//
// The caller closes everything the lexer is inside of at the end of a line, so the lexer is never there
lex_next_string_token :: proc(lexer: ^Lexer) -> (kind: shared.TokenKind) {
    mode := lexer.modes[len(lexer.modes) - 1].(LexerMode_String)

    if !mode.is_line && lexer.src[lexer.pos] == '"' {
        lexer.pos += 1

        pop(&lexer.modes)

        kind = ._String_Closer

        return
    }

    if !mode.is_raw && lexer.src[lexer.pos] == '@' && peek(lexer, 1) == '(' {
        lexer.pos += 2

        append(&lexer.modes, LexerMode_Interpolation { opener_index = lexer.token_index })

        kind = ._Interpolation_Opener

        return
    }

    start := lexer.pos

    consume_string_text(lexer, mode)

    if !mode.is_raw { validate_string_text(lexer, start) }

    kind = ._String_Text

    return
}

// Consumes a string's text until the end of the line (or the file), until the `"` that closes an inline string, or
// until a `@(` outside a raw string
//
// Outside a raw string, a `\` and the character after it are consumed together, so `\"` doesn't close the string
@(private="file")
consume_string_text :: proc(lexer: ^Lexer, mode: LexerMode_String) {
    for !is_line_end(lexer) {
        char := lexer.src[lexer.pos]

        if !mode.is_line && char == '"' { return }
        if !mode.is_raw && char == '@' && peek(lexer, 1) == '(' { return }

        lexer.pos += 1

        if !mode.is_raw && char == '\\' && !is_line_end(lexer) { lexer.pos += 1 }
    }
}
