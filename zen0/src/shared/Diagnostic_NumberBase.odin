package zen0__shared

// A scale whose base is below 2
Diagnostic_NumberBase :: struct {
    token_index: TokenIndex, // The number
    pos: ByteOffset,         // The base's first digit
}
