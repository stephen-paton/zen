package zen0__tests__parser

import "core:reflect"
import "core:strings"
import "core:testing"

import "../../src/lexer"
import "../../src/parser"
import "../../src/shared"

@(test)
test_diagnostic_variants :: proc(t: ^testing.T) {
    covered: map[typeid]bool
    defer delete(covered)

    expect_reported(t, &covered, shared.Diagnostic_Expected, "x := (", "expected an expression, found the end of the file")
    expect_reported(t, &covered, shared.Diagnostic_DocOrphan, "x :: a\n|> Nothing next", "doc comment has nothing to document")
    expect_reported(t, &covered, shared.Diagnostic_DocFileLate, "x :: a\n|^ Too late", "a file doc comment must come before the first declaration")
    expect_reported(t, &covered, shared.Diagnostic_NumberDigit, "1z", "`z` isn't a decimal digit")
    expect_reported(t, &covered, shared.Diagnostic_NumberSeparator, "1_", "`_` must be between two digits")
    expect_reported(t, &covered, shared.Diagnostic_NumberNoDigits, "0h", "expected a hex digit after `0h`")
    expect_reported(t, &covered, shared.Diagnostic_NumberNoPower, "4x5", "`x5` needs `p` and a power")
    expect_reported(t, &covered, shared.Diagnostic_NumberNoBase, "4p3", "`p` needs `x` and a base before it")
    expect_reported(t, &covered, shared.Diagnostic_NumberPoint, "1.5.6", "a number has at most one point, before any scale")
    expect_reported(t, &covered, shared.Diagnostic_NumberScaleRepeated, "4x5x6", "a number has at most one scale")
    expect_reported(t, &covered, shared.Diagnostic_NumberBase, "1x1p5", "a scale's base must be at least 2")
    expect_reported(t, &covered, shared.Diagnostic_StringUnclosed, "\"", "string has no closing `\"`")
    expect_reported(t, &covered, shared.Diagnostic_InterpolationUnclosed, "\"@(a", "`@(` has no closing `)`")
    expect_reported(t, &covered, shared.Diagnostic_StringEscape, "\"a\\", "`\\` has nothing after it")
    expect_reported(t, &covered, shared.Diagnostic_StringUnicodeOpener, "\"\\u\"", "`\\u` needs `{` and hex digits")
    expect_reported(t, &covered, shared.Diagnostic_StringUnicodeCloser, "\"\\u{41", "expected a hex digit or `}`")
    expect_reported(t, &covered, shared.Diagnostic_StringUnicodeDigits, "\"\\u{}\"", "`\\u{…}` needs 1 to 6 hex digits")
    expect_reported(t, &covered, shared.Diagnostic_StringUnicodeValue, "\"\\u{D800}\"", "`\\u{D800}` isn't a Unicode scalar value")
    expect_reported(t, &covered, shared.Diagnostic_RawMisplaced, "@raw", "`@raw` must come directly before a string")
    expect_reported(t, &covered, shared.Diagnostic_RangeChained, "x := a....<b", "a range can't be an end of another range")
    expect_reported(t, &covered, shared.Diagnostic_ArgumentMisplaced, "x := f(a = 1, 2)", "a positional argument can't follow a named one")
    expect_reported(t, &covered, shared.Diagnostic_DelimiterUnclosed, "(", "`(` has no closing `)`")
    expect_reported(t, &covered, shared.Diagnostic_DelimiterUnopened, "(}", "`}` has no opening `{`")
    expect_reported(t, &covered, shared.Diagnostic_NestingTooDeep, strings.concatenate({ "x := ", strings.repeat("- ", parser.NESTING_DEPTH_MAX, context.temp_allocator), "1" }, context.temp_allocator), "expression is nested too deeply")

    // and every variant has a case (so a new variant fails here until it gets one)
    for variant in reflect.type_info_base(type_info_of(shared.Diagnostic)).variant.(reflect.Type_Info_Union).variants {
        testing.expectf(t, covered[variant.id], "%v has no case", variant.id)
    }
}

// Expects `src`, lexed and parsed as a whole file (with its doc comments attached), to report a `variant` diagnostic
// reading exactly `expected` (among any others), and marks `variant` as covered
@(private="file")
expect_reported :: proc(t: ^testing.T, covered: ^map[typeid]bool, variant: typeid, src: string, expected: string, loc := #caller_location) {
    covered[variant] = true

    token_list, lexer_diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(lexer_diagnostics)

    fixture := make_fixture(src)
    defer delete_fixture(&fixture)

    parser.parse_file(&fixture.parser)

    tree := parser.build_tree(&fixture.parser)
    defer shared.delete_tree(&tree)

    parser.attach_docs(&tree, fixture.token_list[:])

    for diagnostics in ([][]shared.Diagnostic{ lexer_diagnostics[:], tree.diagnostics[:] }) {
        for diagnostic in diagnostics {
            if reflect.union_variant_typeid(diagnostic) != variant { continue }

            message := shared.diagnostic_message(diagnostic, src, token_list[:])
            defer delete(message)

            if message == expected { return }
        }
    }

    testing.expectf(t, false, "%q doesn't report %v reading %q", src, variant, expected, loc = loc)
}
