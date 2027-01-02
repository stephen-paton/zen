package zen0__driver

import "core:slice"

import "../shared"

// Sorts `diagnostics` by where they point (their token, then their byte), keeping the order of any that point at the
// same place
sort_diagnostics :: proc(diagnostics: []shared.Diagnostic, token_list: []shared.Token) {
    keyed_diagnostics := make([]KeyedDiagnostic, len(diagnostics))
    defer delete(keyed_diagnostics)

    for diagnostic, i in diagnostics {
        keyed_diagnostics[i] = { token_index = shared.get_diagnostic_token_index(diagnostic), pos = shared.get_diagnostic_pos(diagnostic, token_list), diagnostic = diagnostic }
    }

    slice.stable_sort_by(keyed_diagnostics, points_before)

    for keyed_diagnostic, i in keyed_diagnostics { diagnostics[i] = keyed_diagnostic.diagnostic }
}

// A diagnostic with where it points worked out, for `sort_diagnostics` to sort on
@(private="file")
KeyedDiagnostic :: struct {
    token_index: shared.TokenIndex, // The token it points at
    pos: shared.ByteOffset,         // The byte it points at
    diagnostic: shared.Diagnostic,  // The diagnostic itself
}

// Returns whether `a` points before `b` (at an earlier token, or earlier in the same token)
@(private="file")
points_before :: proc(a: KeyedDiagnostic, b: KeyedDiagnostic) -> (is: bool) {
    return a.token_index < b.token_index || a.token_index == b.token_index && a.pos < b.pos
}
