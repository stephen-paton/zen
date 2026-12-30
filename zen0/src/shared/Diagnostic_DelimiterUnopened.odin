package zen0__shared

// A closer (`)`, `}` or `]`) that matches no opener
Diagnostic_DelimiterUnopened :: struct {
    token_index: TokenIndex, // The closer
}
