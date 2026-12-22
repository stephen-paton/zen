package zen0__shared

// A token other than `tokens` or `categories`, found where one of them was expected
Diagnostic_Expected :: struct {
    tokens: bit_set[TokenKind],            // The tokens that were expected
    categories: bit_set[ExpectedCategory], // The categories that were expected (each standing for many tokens)
    token_index: i32,                      // The token that was found
}
