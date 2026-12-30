package zen0__shared

// A `p` in a number with no `x` and base before it
Diagnostic_NumberNoBase :: struct {
    token_index: TokenIndex, // The number
    pos: ByteOffset,         // The `p`
}
