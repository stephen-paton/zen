package zen0__shared

// A `@raw` that isn't followed (after any spaces or tabs on its line) by a string
Diagnostic_RawMisplaced :: struct {
    token_index: TokenIndex, // The `@raw`
}
