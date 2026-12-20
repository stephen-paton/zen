package zen0__parser

import "../shared"

// Record a diagnostic, without consuming anything
error :: proc(parser: ^Parser, problem: shared.Problem) {
    if expected, ok := problem.(shared.Problem_Expected); ok { assert(expected.tokens != {} || expected.categories != {}, "expected nothing") }

    append(&parser.events, Event_Error { problem = problem })
}
