package zen0__shared

// Returns the byte `diagnostic` points at (its token's start, if it points at the whole token)
get_diagnostic_pos :: proc(diagnostic: Diagnostic, token_list: []Token) -> (pos: ByteOffset) {
    switch variant in diagnostic {
        case Diagnostic_Expected:
            pos = token_list[variant.token_index].start
        case Diagnostic_DocOrphan:
            pos = token_list[variant.token_index].start
        case Diagnostic_DocFileLate:
            pos = token_list[variant.token_index].start
        case Diagnostic_NumberDigit:
            pos = variant.pos
        case Diagnostic_NumberSeparator:
            pos = variant.pos
        case Diagnostic_NumberNoDigits:
            pos = variant.pos
        case Diagnostic_NumberNoPower:
            pos = variant.pos
        case Diagnostic_NumberNoBase:
            pos = variant.pos
        case Diagnostic_NumberPoint:
            pos = variant.pos
        case Diagnostic_NumberScaleRepeated:
            pos = variant.pos
        case Diagnostic_NumberBase:
            pos = variant.pos
        case Diagnostic_StringUnclosed:
            pos = token_list[variant.token_index].start
        case Diagnostic_InterpolationUnclosed:
            pos = token_list[variant.token_index].start
        case Diagnostic_StringEscape:
            pos = variant.pos
        case Diagnostic_StringUnicodeOpener:
            pos = variant.pos
        case Diagnostic_StringUnicodeCloser:
            pos = variant.pos
        case Diagnostic_StringUnicodeDigits:
            pos = variant.pos
        case Diagnostic_StringUnicodeValue:
            pos = variant.pos
        case Diagnostic_RawMisplaced:
            pos = token_list[variant.token_index].start
        case Diagnostic_RangeChained:
            pos = token_list[variant.token_index].start
        case Diagnostic_ArgumentMisplaced:
            pos = token_list[variant.token_index].start
        case Diagnostic_DelimiterUnclosed:
            pos = token_list[variant.token_index].start
        case Diagnostic_DelimiterUnopened:
            pos = token_list[variant.token_index].start
        case Diagnostic_NestingTooDeep:
            pos = token_list[variant.token_index].start
    }

    return
}
