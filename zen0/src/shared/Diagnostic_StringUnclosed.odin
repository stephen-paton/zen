package zen0__shared

// An inline string that reaches the end of its line (or the file) without its closing `"`
Diagnostic_StringUnclosed :: struct {
    token_index: TokenIndex, // The `"` that opens it
}
