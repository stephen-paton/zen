package zen0__tests__parser

import "../../src/shared"

// The token `diagnostic` points at
diagnostic_token_index :: proc(diagnostic: shared.Diagnostic) -> (token_index: i32) {
    switch variant in diagnostic {
        case shared.Diagnostic_Expected:
            token_index = variant.token_index
        case shared.Diagnostic_DocOrphan:
            token_index = variant.token_index
        case shared.Diagnostic_DocFileLate:
            token_index = variant.token_index
    }

    return
}
