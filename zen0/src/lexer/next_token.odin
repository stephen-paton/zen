package zen0__lexer

import "core:unicode/utf8"

next_token :: proc(lexer: ^Lexer) -> (token: Token) {
    start := lexer.pos

    if lexer.pos >= len(lexer.src) {
        token = { kind = ._EOF, start = start, length = 0 }

        return
    }

    kind: TokenKind

    char := lexer.src[lexer.pos]

    switch {
        case char == ' ' || char == '\t':
            for lexer.pos < len(lexer.src) && (lexer.src[lexer.pos] == ' ' || lexer.src[lexer.pos] == '\t') { lexer.pos += 1}

            kind = ._Whitespace
        case char == '\n':
            lexer.pos += 1

            kind = ._Newline
        case char == '\r' && peek(lexer, 1) == '\n':
            lexer.pos += 2
            
            kind = ._Newline
        case char == '|' && peek(lexer, 1) == ':':
            lexer.pos += 2

            kind = ._Continuation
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
        case char == '|' && peek(lexer, 1) == '<':
            lexer.pos += 2

            lex_comment_body(lexer, closable = false)

            kind = ._Comment_Doc_Prev
        case char >= 'A' && char <= 'Z':
            lexer.pos += 1

            for lexer.pos < len(lexer.src) && is_identifier_char(lexer.src[lexer.pos]) { lexer.pos += 1 }

            kind = ._Identifier_Type
        case char >= 'a' && char <= 'z':
            lexer.pos += 1

            for lexer.pos < len(lexer.src) && is_identifier_char(lexer.src[lexer.pos]) { lexer.pos += 1 }

            kind = ._Identifier_Value
        case:
            _, size := utf8.decode_rune_in_string(lexer.src[lexer.pos:])

            lexer.pos += size

            kind = ._Unknown
    }

    token = { kind = kind, start = start, length = lexer.pos - start }

    return
}
