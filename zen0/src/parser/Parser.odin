package zen0__parser

import "../shared"

// The state of parsing one file's tokens into events and diagnostics
Parser :: struct {
    token_list: []shared.Token,                                // Every token of the file
    significant_token_indices: []shared.TokenIndex,            // The indices of the tokens the parser sees
    matched_delimiter_indices: []shared.SignificantTokenIndex, // For each significant token, the position of its closer if it is an opener, or of its opener if it is a closer (`SIGNIFICANT_TOKEN_INDEX_NONE` if neither)
    implicit_region_ends: []shared.SignificantTokenIndex,      // For each significant token, the position where indentation ends the region it opens (`SIGNIFICANT_TOKEN_INDEX_NONE` if it isn't such an opener)
    pos: shared.SignificantTokenIndex,                         // The position of the significant token the parser is at
    end_pos: Maybe(shared.SignificantTokenIndex),              // Where what is being parsed ends (an interpolation, or a delimited region's contents), from which the parser sees the end of the file
    delimited_region: DelimitedRegion,                         // The innermost delimited region around the parser (nil outside every region)
    is_ignoring_newlines: bool,                                // Whether the parser is ignoring newlines
    nesting_depth: int,                                        // How many expressions the parser is nested inside
    peek_count: int,                                           // How many times the parser has looked ahead since it last advanced
    events: [dynamic]Event,                                    // What the parser has recorded so far (turned into the tree by `build_tree`)
    unfinished_marker_event_indices: [dynamic]EventIndex,      // The `event_index` of each marker not yet finished or abandoned, innermost last
    diagnostics: [dynamic]shared.Diagnostic,                   // The diagnostics reported so far, in the order found (moved into the tree by `build_tree`)
    last_recorded_error_token_index: Maybe(shared.TokenIndex), // The token of the last error recorded by `record_error`, if any (which drops any error at or before it)
}
