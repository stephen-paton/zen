package zen0__tests__parser

import "../../src/shared"

// Returns the token `diagnostic` points at
diagnostic_token_index :: proc(diagnostic: shared.Diagnostic) -> (token_index: shared.TokenIndex) {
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
        case shared.Diagnostic_StringUnclosed:
            token_index = variant.token_index
        case shared.Diagnostic_InterpolationUnclosed:
            token_index = variant.token_index
        case shared.Diagnostic_StringEscape:
            token_index = variant.token_index
        case shared.Diagnostic_StringUnicodeOpener:
            token_index = variant.token_index
        case shared.Diagnostic_StringUnicodeCloser:
            token_index = variant.token_index
        case shared.Diagnostic_StringUnicodeDigits:
            token_index = variant.token_index
        case shared.Diagnostic_StringUnicodeValue:
            token_index = variant.token_index
        case shared.Diagnostic_RawMisplaced:
            token_index = variant.token_index
        case shared.Diagnostic_RangeChained:
            token_index = variant.token_index
        case shared.Diagnostic_ArgumentMisplaced:
            token_index = variant.token_index
        case shared.Diagnostic_DelimiterUnclosed:
            token_index = variant.token_index
        case shared.Diagnostic_DelimiterUnopened:
            token_index = variant.token_index
        case shared.Diagnostic_NestingTooDeep:
            token_index = variant.token_index
    }

    return
}
