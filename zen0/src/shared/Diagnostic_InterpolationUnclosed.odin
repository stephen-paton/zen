package zen0__shared

// An interpolation that reaches the end of its line (or the file) without its closing `)`
Diagnostic_InterpolationUnclosed :: struct {
    token_index: TokenIndex, // The `@(` that opens it
}
