package zen0__tests__lexer

ExpectedDiagnostic :: struct {
    message: string, // What `diagnostic_message` renders
    number: string,  // The source text of the number the diagnostic points at
    at: string,      // The source from the diagnostic's `pos` to the end of that number
}
