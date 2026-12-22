package zen0__shared

// A `\` in a string's text that isn't a known escape (or has nothing after it)
Diagnostic_StringEscape :: struct {
    token_index: i32, // The text
    pos: i32,         // The `\`
}
