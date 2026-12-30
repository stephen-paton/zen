package zen0__shared

// An expression nested deeper than the parser allows (such as `f(f(f(…)))` with too many levels)
Diagnostic_NestingTooDeep :: struct {
    token_index: TokenIndex, // The first token of the expression past the limit
}
