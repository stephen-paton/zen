package zen0__tests__lexer

import "../../src/shared"

// The number token and the position `diagnostic` points at, or `ok` is false if it isn't a number diagnostic
number_diagnostic_location :: proc(diagnostic: shared.Diagnostic) -> (token_index: i32, pos: i32, ok: bool) {
    switch variant in diagnostic {
        case shared.Diagnostic_Expected, shared.Diagnostic_DocOrphan, shared.Diagnostic_DocFileLate:
            return
        case shared.Diagnostic_NumberDigit:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_NumberSeparator:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_NumberNoDigits:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_NumberNoPower:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_NumberNoBase:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_NumberPoint:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_NumberScaleRepeated:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_NumberBase:
            token_index, pos = variant.token_index, variant.pos
    }

    ok = true

    return
}
