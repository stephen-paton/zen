package zen0__lexer

// An interpolation the lexer is inside of (after its `@(`)
LexerMode_Interpolation :: struct {
    opener_index: i32, // The `@(` (for `Diagnostic_InterpolationUnclosed`)
    depth: i32,        // How many `(` inside it are still open (a `)` closes it only at 0)
}
