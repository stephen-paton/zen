package zen0__tests__parser

import "../../src/shared"

// A significant token the parser is expected to see
ExpectedToken :: struct {
    kind: shared.TokenKind, // The token's kind
    text: string,           // The token's source text
}
