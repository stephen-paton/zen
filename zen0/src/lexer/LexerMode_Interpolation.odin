package zen0__lexer

import "../shared"

// An interpolation the lexer is inside of (after its `@(`)
LexerMode_Interpolation :: struct {
    opener_index: shared.TokenIndex, // The `@(` (for `Diagnostic_InterpolationUnclosed`)
    depth: i32,                      // How many `(` inside it are still open (a `)` closes it only at 0)
}
