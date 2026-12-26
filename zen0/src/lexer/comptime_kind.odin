package zen0__lexer

import "../shared"

// Returns the kind of the compile-time name `text` (including its `$`), or `_Unknown` if it is not one (a bare `$`, a
// digit after the `$`, or a bare `$_`)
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
