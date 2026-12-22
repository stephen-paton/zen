package zen0__shared

// A `\u{…}` escape whose value isn't a Unicode scalar value (above `10FFFF`, or a surrogate)
Diagnostic_StringUnicodeValue :: struct {
    token_index: i32, // The text
    pos: i32,         // The `\`
}
