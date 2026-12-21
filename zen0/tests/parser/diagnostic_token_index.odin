package zen0__tests__parser

import "../../src/shared"

// The token `diagnostic` points at
diagnostic_token_index :: proc(diagnostic: shared.Diagnostic) -> (token_index: i32) {
    switch variant in diagnostic {
        case shared.Diagnostic_Expected:
            token_index = variant.token_index
        case shared.Diagnostic_DocOrphan:
            token_index = variant.token_index
        case shared.Diagnostic_DocFileLate:
            token_index = variant.token_index
        case shared.Diagnostic_NumberDigit:
            token_index = variant.token_index
        case shared.Diagnostic_NumberSeparator:
            token_index = variant.token_index
        case shared.Diagnostic_NumberNoDigits:
            token_index = variant.token_index
        case shared.Diagnostic_NumberNoPower:
            token_index = variant.token_index
        case shared.Diagnostic_NumberNoBase:
            token_index = variant.token_index
        case shared.Diagnostic_NumberPoint:
            token_index = variant.token_index
        case shared.Diagnostic_NumberScaleRepeated:
            token_index = variant.token_index
        case shared.Diagnostic_NumberBase:
            token_index = variant.token_index
    }

    return
}
