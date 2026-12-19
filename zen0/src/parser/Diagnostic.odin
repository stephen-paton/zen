package zen0__parser

Diagnostic :: struct {
    message: string,
    token_index: int, // The significant token the parser was at when it reported
}
