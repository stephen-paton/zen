package zen0__shared

import "core:strings"

// Writes how `kind` reads in a message, as its spelling quoted (`@give`) or its description (a number)
write_token_kind_text :: proc(builder: ^strings.Builder, kind: TokenKind) {
    switch text in TOKEN_KIND_TEXTS[kind] {
        case TokenKindText_Spelling:
            strings.write_string(builder, "`")
            strings.write_string(builder, text.spelling)
            strings.write_string(builder, "`")
        case TokenKindText_Description:
            strings.write_string(builder, text.description)
    }
}
