package zen0__parser

import "../lexer"

// Something other than `tokens` or `categories` was found
Problem_Expected :: struct {
    tokens: bit_set[lexer.TokenKind],
    categories: bit_set[ExpectedCategory],
}
