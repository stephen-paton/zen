package zen0__shared

// An interpolation that reaches the end of its line (or the file) without its closing `)`
Diagnostic_InterpolationUnclosed :: struct {
    token_index: i32, // The `@(` that opens it
}
