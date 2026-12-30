package zen0__tests__parser

import "core:strings"
import "core:testing"
import "core:time"

import "../../src/lexer"
import "../../src/parser"
import "../../src/shared"

@(test)
test_significant_tokens_linear_time :: proc(t: ^testing.T) {
    // the time taken grows in proportion to the file, however many enclosures are open (a search through every open
    // enclosure at each token would take minutes here)
    testing.set_fail_timeout(t, 10 * time.Second)

    // openers left without a closer
    expect_unmatched_copies(t, "(", 1, {})

    // openers with a closer that closes nothing after each
    expect_unmatched_copies(t, "(]", 2, {})

    // openers with a newline after each (so the next line's indentation ends its region, in the rerun guided by
    // indentation)
    expect_unmatched_copies(t, "(\n", 2, { 0 })

    // a group and a block, then a string whose interpolation ends with its line (and the next line's indentation ends
    // both regions)
    expect_unmatched_copies(t, "( @block { \"@(\n", 6, { 0, 2 })
}

// Expects `COPY_COUNT` copies of `piece` to have no delimiter matched, with the region of each opener at an offset in
// `ending_offsets` ending at the last significant token of its copy
@(private="file")
expect_unmatched_copies :: proc(t: ^testing.T, piece: string, significant_count: int, ending_offsets: []int, loc := #caller_location) {
    src := strings.repeat(piece, COPY_COUNT, context.temp_allocator)

    token_list, lexer_diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(lexer_diagnostics)

    significant_token_indices, matched_delimiter_indices, implicit_region_ends := parser.find_significant_tokens_and_match_delimiters(token_list[:])
    defer delete(significant_token_indices)
    defer delete(matched_delimiter_indices)
    defer delete(implicit_region_ends)

    // every copy's significant tokens, then the end of the file
    if !testing.expect_value(t, len(significant_token_indices), COPY_COUNT * significant_count + 1, loc) { return }

    for pos in 0..<len(significant_token_indices) {
        offset := pos % significant_count
        expected_end := parser.SIGNIFICANT_TOKEN_INDEX_NONE

        for ending_offset in ending_offsets {
            if pos < COPY_COUNT * significant_count && offset == ending_offset { expected_end = shared.SignificantTokenIndex(pos - offset + significant_count - 1) }
        }

        if !testing.expect_value(t, matched_delimiter_indices[pos], parser.SIGNIFICANT_TOKEN_INDEX_NONE, loc) { return }

        if !testing.expect_value(t, implicit_region_ends[pos], expected_end, loc) { return }
    }
}

// How many copies of each piece the test makes
@(private="file")
COPY_COUNT :: 100_000
