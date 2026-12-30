package zen0__shared

// A run of the source text, with its kind
Token :: struct {
    kind: TokenKind,   // The token's kind
    start: ByteOffset, // The byte offset where the token starts
    length: i32,       // The token's length in bytes
}
