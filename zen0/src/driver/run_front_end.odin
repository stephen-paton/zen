package zen0__driver

import "../lexer"
import "../parser"

// Runs every stage of the front end over `src`, gathering what they produce
//
// `src` must be at most `SOURCE_SIZE_MAX` bytes, and source nested near the limit needs a large stack (see
// `run_on_large_stack`)
//
// `output` must be freed by `delete_front_end_output`
run_front_end :: proc(src: string) -> (output: FrontEndOutput) {
    output.token_list, output.diagnostics = lexer.lex_all(src)

    significant_token_indices, matched_delimiter_indices, implicit_region_ends := parser.find_significant_tokens_and_match_delimiters(output.token_list[:])
    defer delete(implicit_region_ends)
    defer delete(matched_delimiter_indices)
    defer delete(significant_token_indices)

    file_parser := parser.Parser { token_list = output.token_list[:], significant_token_indices = significant_token_indices[:], matched_delimiter_indices = matched_delimiter_indices[:], implicit_region_ends = implicit_region_ends[:] }
    defer delete(file_parser.diagnostics)
    defer delete(file_parser.unfinished_marker_event_indices)
    defer delete(file_parser.events)

    parser.parse_file(&file_parser)

    output.tree = parser.build_tree(&file_parser)
    parser.attach_docs(&output.tree, output.token_list[:])

    // the lexer's diagnostics, then the tree's
    append(&output.diagnostics, ..output.tree.diagnostics[:])
    sort_diagnostics(output.diagnostics[:], output.token_list[:])

    return
}
