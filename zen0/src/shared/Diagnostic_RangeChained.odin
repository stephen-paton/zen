package zen0__shared

// A range operator directly after a range (`0..<5..<9`, where a range would be an end of another range)
Diagnostic_RangeChained :: struct {
    token_index: i32, // The second range operator
}
