package zen0__parser

// Record a diagnostic, without consuming anything
error :: proc(parser: ^Parser, problem: Problem) {
    if expected, ok := problem.(Problem_Expected); ok { assert(expected.tokens != {} || expected.categories != {}, "expected nothing") }

    append(&parser.events, Event_Error { problem = problem })
}
