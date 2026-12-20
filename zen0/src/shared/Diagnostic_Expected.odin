package zen0__shared

// Something other than `tokens` or `categories` was found
Diagnostic_Expected :: struct {
    tokens: bit_set[TokenKind],
    categories: bit_set[ExpectedCategory],
    token_index: i32, // The token that was found
}
