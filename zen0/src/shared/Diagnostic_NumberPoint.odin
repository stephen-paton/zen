package zen0__shared

// A second point in a number, or a point in its scale
Diagnostic_NumberPoint :: struct {
    token_index: TokenIndex, // The number
    pos: ByteOffset,         // The `.`
}
