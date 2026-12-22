package zen0__lexer

import "../shared"

// Closes everything the lexer is inside of, at the end of a line (or the file), reporting the innermost thing left open
//
// A `|"` line is closed by the end of its line, so it is never what is left open
close_modes :: proc(lexer: ^Lexer) {
    #reverse for mode in lexer.modes {
        switch variant in mode {
            case LexerMode_String:
                if variant.is_line { continue }

                append(&lexer.diagnostics, shared.Diagnostic_StringUnclosed { token_index = variant.opener_index })
            case LexerMode_Interpolation:
                append(&lexer.diagnostics, shared.Diagnostic_InterpolationUnclosed { token_index = variant.opener_index })
        }

        break
    }

    clear(&lexer.modes)
}
