package zen0__tests__driver

import "core:testing"

import "../../src/driver"
import "../../src/shared"

@(test)
test_sort_diagnostics :: proc(t: ^testing.T) {
    // two numbers, `0b2` and `0b22`
    token_list := []shared.Token {
        { kind = ._Number, start = 0 },
        { kind = ._Whitespace, start = 3 },
        { kind = ._Number, start = 4 },
        { kind = ._EOF, start = 8 },
    }

    // by token, then by byte within a token
    diagnostics := []shared.Diagnostic {
        shared.Diagnostic_NumberDigit { token_index = 2, pos = 7, base = ._Binary },
        shared.Diagnostic_NumberDigit { token_index = 2, pos = 6, base = ._Binary },
        shared.Diagnostic_NumberDigit { token_index = 0, pos = 2, base = ._Binary },
    }
    driver.sort_diagnostics(diagnostics, token_list)
    testing.expect_value(t, diagnostics[0], shared.Diagnostic(shared.Diagnostic_NumberDigit { token_index = 0, pos = 2, base = ._Binary }))
    testing.expect_value(t, diagnostics[1], shared.Diagnostic(shared.Diagnostic_NumberDigit { token_index = 2, pos = 6, base = ._Binary }))
    testing.expect_value(t, diagnostics[2], shared.Diagnostic(shared.Diagnostic_NumberDigit { token_index = 2, pos = 7, base = ._Binary }))

    // a diagnostic pointing at a whole token sorts as pointing at its start
    diagnostics = []shared.Diagnostic {
        shared.Diagnostic_NumberDigit { token_index = 2, pos = 6, base = ._Binary },
        shared.Diagnostic_DocOrphan { token_index = 2 },
    }
    driver.sort_diagnostics(diagnostics, token_list)
    testing.expect_value(t, diagnostics[0], shared.Diagnostic(shared.Diagnostic_DocOrphan { token_index = 2 }))
    testing.expect_value(t, diagnostics[1], shared.Diagnostic(shared.Diagnostic_NumberDigit { token_index = 2, pos = 6, base = ._Binary }))

    // those pointing at the same place keep their order, either way round
    diagnostics = []shared.Diagnostic {
        shared.Diagnostic_DocOrphan { token_index = 2 },
        shared.Diagnostic_DocFileLate { token_index = 0 },
        shared.Diagnostic_RawMisplaced { token_index = 0 },
    }
    driver.sort_diagnostics(diagnostics, token_list)
    testing.expect_value(t, diagnostics[0], shared.Diagnostic(shared.Diagnostic_DocFileLate { token_index = 0 }))
    testing.expect_value(t, diagnostics[1], shared.Diagnostic(shared.Diagnostic_RawMisplaced { token_index = 0 }))
    testing.expect_value(t, diagnostics[2], shared.Diagnostic(shared.Diagnostic_DocOrphan { token_index = 2 }))

    diagnostics = []shared.Diagnostic {
        shared.Diagnostic_RawMisplaced { token_index = 0 },
        shared.Diagnostic_DocFileLate { token_index = 0 },
    }
    driver.sort_diagnostics(diagnostics, token_list)
    testing.expect_value(t, diagnostics[0], shared.Diagnostic(shared.Diagnostic_RawMisplaced { token_index = 0 }))
    testing.expect_value(t, diagnostics[1], shared.Diagnostic(shared.Diagnostic_DocFileLate { token_index = 0 }))
}
