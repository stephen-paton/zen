package zen0__lexer

import "core:unicode/utf8"

import "../shared"

// Lexes the next token (an `_EOF` token once the source is used up), reporting any diagnostics into `lexer.diagnostics`
next_token :: proc(lexer: ^Lexer) -> (token: shared.Token) {
    defer lexer.token_index += 1

    start := lexer.pos

    if len(lexer.modes) > 0 && is_line_end(lexer) { close_modes(lexer) }

    if len(lexer.modes) > 0 {
        if _, is_string := lexer.modes[len(lexer.modes) - 1].(LexerMode_String); is_string {
            string_kind := next_string_token(lexer)

            token = { kind = string_kind, start = shared.ByteOffset(start), length = i32(lexer.pos - start) }

            return
        }
    }

    if lexer.pos >= len(lexer.src) {
        track_raw(lexer, ._EOF)

        token = { kind = ._EOF, start = shared.ByteOffset(start), length = 0 }

        return
    }

    kind: shared.TokenKind

    char := lexer.src[lexer.pos]

    switch {
        case char == ' ' || char == '\t':
            consume_whitespace_chars(lexer)

            kind = ._Whitespace
        case char == '\n':
            lexer.pos += 1

            kind = ._Newline
        case char == '\r' && peek(lexer, 1) == '\n':
            lexer.pos += 2

            kind = ._Newline
        case char == '|' && peek(lexer, 1) == '-':
            lexer.pos += 2

            lex_comment_body(lexer, closable = true)

            kind = ._Comment
        case char == '|' && peek(lexer, 1) == '^':
            lexer.pos += 2

            lex_comment_body(lexer, closable = false)

            kind = ._Comment_Doc_File
        case char == '|' && peek(lexer, 1) == '>':
            lexer.pos += 2

            lex_comment_body(lexer, closable = false)

            kind = ._Comment_Doc_Next
        case char == '|' && peek(lexer, 1) == '"':
            lexer.pos += 2

            open_string(lexer, is_line = true)

            kind = ._String_Line
        case char == '|' && peek(lexer, 1) == '<':
            lexer.pos += 2

            lex_comment_body(lexer, closable = false)

            kind = ._Comment_Doc_Prev
        case char == '@' && is_identifier_char(peek(lexer, 1)):
            lexer.pos += 2

            consume_identifier_chars(lexer)

            kind = keyword_kind(lexer.src[start:lexer.pos])
        case char == '$':
            lexer.pos += 1

            consume_identifier_chars(lexer)

            kind = comptime_kind(lexer.src[start:lexer.pos])
        case char == '_' && is_identifier_char(peek(lexer, 1)):
            lexer.pos += 2

            consume_identifier_chars(lexer)

            kind = ._Identifier_Variant
        case char >= 'A' && char <= 'Z':
            lexer.pos += 1

            consume_identifier_chars(lexer)

            kind = ._Identifier_Type
        case char >= 'a' && char <= 'z':
            lexer.pos += 1

            consume_identifier_chars(lexer)

            kind = ._Identifier_Value
        case char >= '0' && char <= '9':
            lexer.pos += 1

            consume_number_chars(lexer)
            validate_number(lexer, start)

            kind = ._Number
        case char == '"':
            lexer.pos += 1

            open_string(lexer, is_line = false)

            kind = ._String_Opener
        case char == '.' && peek(lexer, 1) == '.' && peek(lexer, 2) == '<':
            lexer.pos += 3

            kind = ._Dot_Dot_LessThan
        case char == '.' && peek(lexer, 1) == '.' && peek(lexer, 2) == '=':
            lexer.pos += 3

            kind = ._Dot_Dot_Equals
        case char == '.' && peek(lexer, 1) == '.':
            lexer.pos += 2

            kind = ._Dot_Dot
        case char == '.':
            lexer.pos += 1

            kind = ._Dot
        case char == '_':
            lexer.pos += 1

            kind = ._Underscore
        case char == ':':
            lexer.pos += 1

            kind = ._Colon
        case char == ',':
            lexer.pos += 1

            kind = ._Comma
        case char == '(':
            lexer.pos += 1

            if len(lexer.modes) > 0 {
                interpolation := &lexer.modes[len(lexer.modes) - 1].(LexerMode_Interpolation)

                interpolation.depth += 1
            }

            kind = ._Delimiter_Opener_Paren
        case char == ')':
            lexer.pos += 1

            kind = ._Delimiter_Closer_Paren

            if len(lexer.modes) > 0 {
                interpolation := &lexer.modes[len(lexer.modes) - 1].(LexerMode_Interpolation)

                if interpolation.depth == 0 {
                    pop(&lexer.modes)

                    kind = ._Interpolation_Closer
                }
                else { interpolation.depth -= 1 }
            }
        case char == '{':
            lexer.pos += 1

            kind = ._Delimiter_Opener_Brace
        case char == '}':
            lexer.pos += 1

            kind = ._Delimiter_Closer_Brace
        case char == '[':
            lexer.pos += 1

            kind = ._Delimiter_Opener_Bracket
        case char == ']':
            lexer.pos += 1

            kind = ._Delimiter_Closer_Bracket
        case char == '+' || char == '-' || char == '*' || char == '/' || char == '%' || char == '=' || char == '<' || char == '>' || char == '!':
            kind = lex_operator(lexer)
        case char == '@':
            lexer.pos += 1

            kind = ._BuiltinLibrary
        case:
            _, size := utf8.decode_rune_in_string(lexer.src[lexer.pos:])

            lexer.pos += size

            kind = ._Unknown
    }

    track_raw(lexer, kind)

    token = { kind = kind, start = shared.ByteOffset(start), length = i32(lexer.pos - start) }

    return
}
