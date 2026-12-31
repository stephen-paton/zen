package zen0__tests__parser

import "core:log"
import "core:math/rand"
import "core:mem"
import "core:strings"
import "core:testing"

import "../../src/parser"
import "../../src/shared"

@(test)
test_parse_fuzz :: proc(t: ^testing.T) {
    // the regression inputs, then random ones (from the runner's seed, so a run replays with
    // `-define:ODIN_TEST_RANDOM_SEED=<seed>`), must each keep every invariant (see `expect_invariants_kept`)
    fragments: [dynamic]string
    defer delete(fragments)

    for text in shared.TOKEN_KIND_TEXTS {
        if spelling, is_spelling := text.(shared.TokenKindText_Spelling); is_spelling { append(&fragments, spelling.spelling) }
    }

    append(&fragments, ..SAMPLES)

    state := rand.create(t.seed)
    generator := rand.default_random_generator(&state)

    testing.cleanup(t, report_crashed_input, nil)

    for src, i in REGRESSION_FILE_INPUTS {
        expect_invariants_kept(t, src, true)

        if testing.failed(t) {
            log.errorf("input %d of `%s` broke an invariant: %q", i, "REGRESSION_FILE_INPUTS", src)

            fuzz_input = ""

            return
        }
    }

    for src, i in REGRESSION_EXPRESSION_INPUTS {
        expect_invariants_kept(t, src, false)

        if testing.failed(t) {
            log.errorf("input %d of `%s` broke an invariant: %q", i, "REGRESSION_EXPRESSION_INPUTS", src)

            fuzz_input = ""

            return
        }
    }

    for n in 0..<INPUT_COUNT {
        builder := strings.builder_make()
        defer strings.builder_destroy(&builder)

        fragment_count := 1 + rand.int_max(FRAGMENT_COUNT_MAX, generator)

        for i in 0..<fragment_count {
            if i > 0 && rand.int_max(2, generator) == 0 { strings.write_string(&builder, " ") }

            pool := DENSE_FRAGMENTS if rand.int_max(2, generator) == 0 else fragments[:]

            strings.write_string(&builder, rand.choice(pool, generator))
        }

        src := strings.to_string(builder)

        // half are parsed as a file, and half as one expression
        expect_invariants_kept(t, src, n % 2 == 0)

        if testing.failed(t) {
            log.errorf("input %d of seed %d broke an invariant (it belongs in `%s`): %q", n, t.seed, "REGRESSION_FILE_INPUTS" if n % 2 == 0 else "REGRESSION_EXPRESSION_INPUTS", src)

            fuzz_input = ""

            return
        }
    }

    fuzz_input = ""
}

// Samples of the kinds that have no spelling in `TOKEN_KIND_TEXTS` (the other half of an input's fragments are drawn
// from these and every spelling there)
@(private="file")
SAMPLES :: []string {
    "x", "f", "T", "_red", "$_l", "$T", "$n", "1", "0x1F", "1.5", "1_000", "\"s\"", "\"a@(x)b\"", "\"@(", "|\"a",
    "|- c\n", "|> d\n", "|< d\n", "|^ d\n", "@what", "~", " ", "\n", "\n\n", "\n    ", "\n        ",
}

// Logs the input being parsed and the list it belongs in, if the test crashed on it (`fuzz_input` is cleared whenever
// the test ends without crashing)
@(private="file")
report_crashed_input :: proc(_: rawptr) {
    if fuzz_input != "" { log.errorf("crashed on input %q (it belongs in `%s`)", fuzz_input, "REGRESSION_FILE_INPUTS" if fuzz_input_is_file else "REGRESSION_EXPRESSION_INPUTS") }
}

// Inputs that once broke an invariant when parsed as a file, checked before the random ones (each as the log printed
// it)
@(private="file")
REGRESSION_FILE_INPUTS :: []string {}

// Inputs that once broke an invariant when parsed as one expression, checked before the random ones (each as the log
// printed it)
@(private="file")
REGRESSION_EXPRESSION_INPUTS :: []string {}

// Expects `src`, parsed as a file (if `is_file`) or as one expression, not to crash the parser, to give a well formed
// tree, to have every delimiter the pre-pass left unmatched reported exactly once (and no other), and to free
// everything it allocates (and nothing else)
//
// `src` is kept in `fuzz_input` while it's parsed, so that `report_crashed_input` can report it
@(private="file")
expect_invariants_kept :: proc(t: ^testing.T, src: string, is_file: bool) {
    fuzz_input = src
    fuzz_input_is_file = is_file

    // the runner gives each test a tracking allocator unless `ODIN_TEST_TRACK_MEMORY` is false (the flag isn't
    // exported by `core:testing`, so it's read here the same way), and its counts are compared around each input
    when #config(ODIN_TEST_TRACK_MEMORY, true) { tracker := (^mem.Tracking_Allocator)(context.allocator.data) }

    when #config(ODIN_TEST_TRACK_MEMORY, true) {
        allocation_count := len(tracker.allocation_map)
        bad_free_count := len(tracker.bad_free_array)
    }

    // everything the input allocates is freed by the end of this block
    {
        fixture := make_fixture(src)
        defer delete_fixture(&fixture)

        p := &fixture.parser

        // parsing one expression stops where the expression ends, so only the tokens before that are checked
        if is_file { parser.parse_file(p) }
        else {
            root := parser.start(p)

            parser.parse_expression(p)

            _ = parser.complete(p, root, ._File)
        }

        tree := parser.build_tree(p)
        defer shared.delete_tree(&tree)

        expect_tree_valid(t, fixture.token_list[:], &tree)

        unclosed_counts: map[shared.TokenIndex]int
        defer delete(unclosed_counts)

        unopened_counts: map[shared.TokenIndex]int
        defer delete(unopened_counts)

        for diagnostic in tree.diagnostics {
            #partial switch variant in diagnostic {
                case shared.Diagnostic_DelimiterUnclosed:
                    unclosed_counts[variant.token_index] += 1
                case shared.Diagnostic_DelimiterUnopened:
                    unopened_counts[variant.token_index] += 1
            }
        }

        for token_index, pos in fixture.significant_token_indices[:p.pos] {
            kind := fixture.token_list[token_index].kind
            expected_count := 1 if fixture.matched_delimiter_indices[pos] == parser.SIGNIFICANT_TOKEN_INDEX_NONE else 0

            if kind in parser.DELIMITER_OPENERS {
                testing.expectf(t, unclosed_counts[token_index] == expected_count, "an opener is reported %d times, not %d", unclosed_counts[token_index], expected_count)
            }
            else if kind in parser.DELIMITER_CLOSERS {
                testing.expectf(t, unopened_counts[token_index] == expected_count, "a closer is reported %d times, not %d", unopened_counts[token_index], expected_count)
            }
        }
    }

    when #config(ODIN_TEST_TRACK_MEMORY, true) {
        testing.expectf(t, len(tracker.allocation_map) == allocation_count, "%d allocations are never freed", len(tracker.allocation_map) - allocation_count)
        testing.expectf(t, len(tracker.bad_free_array) == bad_free_count, "%d frees are of memory not allocated", len(tracker.bad_free_array) - bad_free_count)
    }
}

// The input being parsed, so that `report_crashed_input` can report it (it runs on the test runner's main thread,
// where the test's own variables can't be reached)
@(private="file")
fuzz_input: string

// Whether `fuzz_input` is parsed as a file (or as one expression), so that `report_crashed_input` can name the list to
// save it in
@(private="file")
fuzz_input_is_file: bool

// How many random inputs are parsed
@(private="file")
INPUT_COUNT :: 300_000

// The most fragments an input is joined from
@(private="file")
FRAGMENT_COUNT_MAX :: 30

// Delimiters and newlines, which half of an input's fragments (at random) are drawn from (an input joins its fragments
// by a space or by nothing)
@(private="file")
DENSE_FRAGMENTS :: []string { "(", ")", "[", "]", "{", "}", "\n", "\n    ", "\n        " }
