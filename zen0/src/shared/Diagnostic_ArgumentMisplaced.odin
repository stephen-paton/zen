package zen0__shared

// A positional argument after a named one (`f(a = 1, 2)`, where every positional argument must come first)
Diagnostic_ArgumentMisplaced :: struct {
    token_index: TokenIndex, // The first token of the positional argument
}
