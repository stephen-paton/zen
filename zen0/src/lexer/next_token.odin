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

            token = { kind = string_kind, start = shared.ByteOffset(start) }

            return
        }
    }

    if lexer.pos >= len(lexer.src) {
        track_raw(lexer, ._EOF)

        token = { kind = ._EOF, start = shared.ByteOffset(start) }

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

            consume_comment_text(lexer, closable = true)

            kind = ._Comment
        case char == '|' && peek(lexer, 1) == '^':
            lexer.pos += 2

            consume_comment_text(lexer, closable = false)

            kind = ._Comment_Doc_File
        case char == '|' && peek(lexer, 1) == '>':
            lexer.pos += 2

            consume_comment_text(lexer, closable = false)

            kind = ._Comment_Doc_Next
        case char == '|' && peek(lexer, 1) == '"':
            lexer.pos += 2

            open_string(lexer, is_line = true)

            kind = ._String_Line
        case char == '|' && peek(lexer, 1) == '<':
            lexer.pos += 2

            consume_comment_text(lexer, closable = false)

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

    token = { kind = kind, start = shared.ByteOffset(start) }

    return
}

// Closes everything the lexer is inside of, at the end of a line (or the file), reporting the innermost thing left open
//
// A `|"` line is closed by the end of its line, so it is never what is left open
@(private="file")
close_modes :: proc(lexer: ^Lexer) {
    #reverse for mode in lexer.modes {
        switch variant in mode {
            case LexerMode_String:
                if variant.is_line { continue }

                append(&lexer.diagnostics, shared.Diagnostic_StringUnclosed { token_index = variant.opener_index })
            case LexerMode_Interpolation:
                append(&lexer.diagnostics, shared.Diagnostic_InterpolationUnclosed { token_index = variant.opener_index })
        }

        break
    }

    clear(&lexer.modes)
}

// Keeps track of a `@raw` waiting for its string, given the kind of the token just lexed
//
// Spaces and tabs keep it waiting, and a string's opener has already used it, so anything else means it is misplaced
@(private="file")
track_raw :: proc(lexer: ^Lexer, kind: shared.TokenKind) {
    if raw_index, is_waiting := lexer.raw_index.?; is_waiting && kind != ._Whitespace {
        append(&lexer.diagnostics, shared.Diagnostic_RawMisplaced { token_index = raw_index })

        lexer.raw_index = nil
    }

    if kind == ._Keyword_Raw { lexer.raw_index = lexer.token_index }
}

// Consumes all whitespace (`[ \t]`) characters until the next non-whitespace character or the end of the file
@(private="file")
consume_whitespace_chars :: proc(lexer: ^Lexer) {
    for lexer.pos < len(lexer.src) && (lexer.src[lexer.pos] == ' ' || lexer.src[lexer.pos] == '\t') { lexer.pos += 1 }
}

// Runs to (and doesn't consume) the end of the line, or to (and does consume) the first encountered `-|` (if a regular
// line comment)
@(private="file")
consume_comment_text :: proc(lexer: ^Lexer, closable: bool) {
    for lexer.pos < len(lexer.src) {
        char := lexer.src[lexer.pos]

        if char == '\n' || (char == '\r' && peek(lexer, 1) == '\n') { return }

        if closable && char == '-' && peek(lexer, 1) == '|' {
            lexer.pos += 2

            return
        }

        lexer.pos += 1
    }
}

// Enters a string whose opener is the token being lexed (using any `@raw` waiting for it)
@(private="file")
open_string :: proc(lexer: ^Lexer, is_line: bool) {
    append(&lexer.modes, LexerMode_String { opener_index = lexer.token_index, is_line = is_line, is_raw = lexer.raw_index != nil })

    lexer.raw_index = nil
}

// Consumes all identifier (`[A-Za-z0-9_]`) characters until the next non-identifier character or the end of the file
@(private="file")
consume_identifier_chars :: proc(lexer: ^Lexer) {
    for lexer.pos < len(lexer.src) && is_identifier_char(lexer.src[lexer.pos]) { lexer.pos += 1 }
}

// Returns the kind of the keyword `text` (including its `@`), or `_Keyword` if it has no kind of its own
//
// The keywords with kinds of their own are the kinds from `_Keyword_Do` to `_Keyword_Return`
@(private="file")
keyword_kind :: proc(text: string) -> (kind: shared.TokenKind) {
    kind = ._Keyword

    for candidate in shared.TokenKind._Keyword_Do..=shared.TokenKind._Keyword_Return {
        if shared.TOKEN_KIND_TEXTS[candidate].(shared.TokenKindText_Spelling).spelling == text {
            kind = candidate

            return
        }
    }

    return
}

// Returns the kind of the compile-time name `text` (including its `$`), or `_Unknown` if it is not one (a bare `$`, a
// digit after the `$`, or a bare `$_`)
@(private="file")
comptime_kind :: proc(text: string) -> (kind: shared.TokenKind) {
    kind = ._Unknown

    if len(text) < 2 { return }

    char := text[1]

    switch {
        case char >= 'A' && char <= 'Z':
            kind = ._Comptime_Type
        case char >= 'a' && char <= 'z':
            kind = ._Comptime_Value
        case char == '_' && len(text) > 2:
            kind = ._Comptime_Label
    }

    return
}

// Consumes all number characters (letters, digits and `_`, a `.` before a letter or digit, and a `+` or `-` directly
// after a `p`) until any other character or the end of the file
@(private="file")
consume_number_chars :: proc(lexer: ^Lexer) {
    for lexer.pos < len(lexer.src) {
        char := lexer.src[lexer.pos]

        if is_identifier_char(char) {
            lexer.pos += 1

            if (char == 'p' || char == 'P') && (peek(lexer, 0) == '+' || peek(lexer, 0) == '-') { lexer.pos += 1 }
        }
        else if char == '.' && is_identifier_char(peek(lexer, 1)) && peek(lexer, 1) != '_' { lexer.pos += 1 }
        else { return }
    }
}
