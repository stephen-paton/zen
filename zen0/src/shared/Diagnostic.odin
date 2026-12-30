package zen0__shared

// Something reported about the source (each variant holds where it points)
Diagnostic :: union #no_nil {
    Diagnostic_Expected,
    Diagnostic_DocOrphan,
    Diagnostic_DocFileLate,
    Diagnostic_NumberDigit,
    Diagnostic_NumberSeparator,
    Diagnostic_NumberNoDigits,
    Diagnostic_NumberNoPower,
    Diagnostic_NumberNoBase,
    Diagnostic_NumberPoint,
    Diagnostic_NumberScaleRepeated,
    Diagnostic_NumberBase,
    Diagnostic_StringUnclosed,
    Diagnostic_InterpolationUnclosed,
    Diagnostic_StringEscape,
    Diagnostic_StringUnicodeOpener,
    Diagnostic_StringUnicodeCloser,
    Diagnostic_StringUnicodeDigits,
    Diagnostic_StringUnicodeValue,
    Diagnostic_RawMisplaced,
    Diagnostic_RangeChained,
    Diagnostic_ArgumentMisplaced,
    Diagnostic_DelimiterUnclosed,
    Diagnostic_DelimiterUnopened,
    Diagnostic_NestingTooDeep,
}
