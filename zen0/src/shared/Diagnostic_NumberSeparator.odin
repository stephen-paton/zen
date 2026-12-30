package zen0__shared

// A `_` in a number that isn't between two digits
Diagnostic_NumberSeparator :: struct {
    token_index: TokenIndex, // The number
    pos: ByteOffset,         // The `_` (the first of a run)
}
