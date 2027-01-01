package zen0__driver

import "../shared"

// Everything the front end produced from one file's source
FrontEndOutput :: struct {
    token_list: [dynamic]shared.Token,       // Every token of the source
    tree: shared.Tree,                       // The tree built from the tokens, with its doc comments attached
    diagnostics: [dynamic]shared.Diagnostic, // The diagnostics reported by every stage, sorted by where they point
}
