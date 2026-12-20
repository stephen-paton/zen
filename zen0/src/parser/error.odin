package zen0__parser

// Record a diagnostic, without consuming anything
error :: proc(parser: ^Parser, message: string) {
    append(&parser.events, Event_Error { message = message })
}
