package zen0__shared

// Returns the token `diagnostic` points at
get_diagnostic_token_index :: proc(diagnostic: Diagnostic) -> (token_index: TokenIndex) {
    switch variant in diagnostic {
        case Diagnostic_Expected:
            token_index = variant.token_index
        case Diagnostic_DocOrphan:
            token_index = variant.token_index
        case Diagnostic_DocFileLate:
            token_index = variant.token_index
        case Diagnostic_NumberDigit:
            token_index = variant.token_index
        case Diagnostic_NumberSeparator:
            token_index = variant.token_index
        case Diagnostic_NumberNoDigits:
            token_index = variant.token_index
        case Diagnostic_NumberNoPower:
            token_index = variant.token_index
        case Diagnostic_NumberNoBase:
            token_index = variant.token_index
        case Diagnostic_NumberPoint:
            token_index = variant.token_index
        case Diagnostic_NumberScaleRepeated:
            token_index = variant.token_index
        case Diagnostic_NumberBase:
            token_index = variant.token_index
        case Diagnostic_StringUnclosed:
            token_index = variant.token_index
        case Diagnostic_InterpolationUnclosed:
            token_index = variant.token_index
        case Diagnostic_StringEscape:
            token_index = variant.token_index
        case Diagnostic_StringUnicodeOpener:
            token_index = variant.token_index
        case Diagnostic_StringUnicodeCloser:
            token_index = variant.token_index
        case Diagnostic_StringUnicodeDigits:
            token_index = variant.token_index
        case Diagnostic_StringUnicodeValue:
            token_index = variant.token_index
        case Diagnostic_RawMisplaced:
            token_index = variant.token_index
        case Diagnostic_RangeChained:
            token_index = variant.token_index
        case Diagnostic_ArgumentMisplaced:
            token_index = variant.token_index
        case Diagnostic_DelimiterUnclosed:
            token_index = variant.token_index
        case Diagnostic_DelimiterUnopened:
            token_index = variant.token_index
        case Diagnostic_NestingTooDeep:
            token_index = variant.token_index
    }

    return
}
