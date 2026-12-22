package zen0__shared

// A run of the source text, with its kind
Token :: struct {
    kind: TokenKind, // The token's kind
    start: i32,      // The byte offset into the source where the token starts
    length: i32,     // The token's length in bytes
}
