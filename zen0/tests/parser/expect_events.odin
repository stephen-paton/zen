package zen0__tests__parser

import "core:testing"

import "../../src/parser"

// Expects the parser's events to be exactly `expected`
expect_events :: proc(t: ^testing.T, p: ^parser.Parser, expected: []parser.Event, loc := #caller_location) {
    testing.expect_value(t, len(p.events), len(expected), loc)

    for i in 0..<min(len(p.events), len(expected)) {
        testing.expect_value(t, p.events[i], expected[i], loc)
    }
}
