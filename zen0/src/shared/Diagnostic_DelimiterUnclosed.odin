package zen0__shared

// An opener (`(`, `{` or `[`) that no closer matches
Diagnostic_DelimiterUnclosed :: struct {
    token_index: TokenIndex, // The opener
}
