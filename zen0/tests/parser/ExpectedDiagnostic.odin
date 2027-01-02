package zen0__tests__parser

// A diagnostic the parser is expected to report
ExpectedDiagnostic :: struct {
    message: string, // What `format_diagnostic_message` renders
    at: string,      // The source text of the token the diagnostic points at
}
