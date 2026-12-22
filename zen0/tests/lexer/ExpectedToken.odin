package zen0__tests__lexer

import "../../src/shared"

// A token the lexer is expected to produce
ExpectedToken :: struct {
    kind: shared.TokenKind, // The token's kind
    text: string,           // The token's source text
}
