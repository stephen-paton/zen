package zen0__shared

// A `_` in a number that isn't between two digits
Diagnostic_NumberSeparator :: struct {
    token_index: i32, // The number
    pos: i32,         // The `_` (the first of a run)
}
