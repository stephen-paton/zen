package zen0__shared

Diagnostic :: struct {
    problem: Problem,
    token_index: i32, // The token the diagnostic is about (for the parser, the significant token it was at when it reported)
}
