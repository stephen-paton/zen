package zen0__tests__lexer

// A diagnostic the lexer is expected to report
ExpectedDiagnostic :: struct {
    message: string, // What `format_diagnostic_message` renders
    token: string,   // The source text of the token the diagnostic points at
    at: string,      // The source from the diagnostic's position to the end of that token (all of it, for a diagnostic without a position of its own)
}
