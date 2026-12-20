package zen0__parser

Diagnostic :: struct {
    message: string,
    token_index: int, // The token the diagnostic is about (for the parser, the significant token it was at when it reported)
}
