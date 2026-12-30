package zen0__tests__lexer

import "../../src/shared"

// Returns the token and the position `diagnostic` points at (the token's start, for a diagnostic without a position of
// its own)
diagnostic_location :: proc(diagnostic: shared.Diagnostic, token_list: []shared.Token) -> (token_index: shared.TokenIndex, pos: shared.ByteOffset) {
    switch variant in diagnostic {
        case shared.Diagnostic_Expected:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_DocOrphan:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_DocFileLate:
            token_index = variant.token_index
            pos = token_list[token_index].start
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
        case shared.Diagnostic_StringUnclosed:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_InterpolationUnclosed:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_StringEscape:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_StringUnicodeOpener:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_StringUnicodeCloser:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_StringUnicodeDigits:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_StringUnicodeValue:
            token_index, pos = variant.token_index, variant.pos
        case shared.Diagnostic_RawMisplaced:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_RangeChained:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_ArgumentMisplaced:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_DelimiterUnclosed:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_DelimiterUnopened:
            token_index = variant.token_index
            pos = token_list[token_index].start
        case shared.Diagnostic_NestingTooDeep:
            token_index = variant.token_index
            pos = token_list[token_index].start
    }

    return
}
