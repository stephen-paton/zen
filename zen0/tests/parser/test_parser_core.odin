package zen0__tests__parser

import "core:testing"

import "../../src/parser"
import "../../src/shared"

@(test)
test_parser_core :: proc(t: ^testing.T) {
    {
        fixture := make_fixture("")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        testing.expect(t, parser.is_at(p, ._EOF))
        expect_events(t, p, {})
    }

    {
        fixture := make_fixture("a |- c\n B")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        testing.expect(t, parser.is_at(p, ._Identifier_Value))
        parser.consume_next_significant_token(p)
        testing.expect(t, parser.is_at(p, ._Newline))
        parser.consume_next_significant_token(p)
        testing.expect(t, parser.is_at(p, ._Identifier_Type))
        parser.consume_next_significant_token(p)
        testing.expect(t, parser.is_at(p, ._EOF))

        expect_events(t, p, { parser.Event_Token {}, parser.Event_Token {}, parser.Event_Token {} })
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        m := parser.start_node(p)
        parser.consume_next_significant_token(p)
        _ = parser.finish_node(p, m, ._File)

        expect_events(t, p, {
            parser.Event_Start { kind = ._File },
            parser.Event_Token {},
            parser.Event_Finish {},
        })
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        m := parser.start_node(p)
        parser.abandon_node(p, m)

        expect_events(t, p, {})
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        m := parser.start_node(p)
        parser.consume_next_significant_token(p)
        parser.abandon_node(p, m)

        expect_events(t, p, {
            parser.Event_Tombstone {},
            parser.Event_Token {},
        })
    }

    {
        fixture := make_fixture("a b")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        inner := parser.start_node(p)
        parser.consume_next_significant_token(p)
        inner_done := parser.finish_node(p, inner, ._Declaration)

        outer := parser.start_parent_node(p, inner_done)
        parser.consume_next_significant_token(p)
        _ = parser.finish_node(p, outer, ._File)

        expect_events(t, p, {
            parser.Event_Start { kind = ._Declaration, forward_parent_distance = 3 },
            parser.Event_Token {},
            parser.Event_Finish {},
            parser.Event_Start { kind = ._File },
            parser.Event_Token {},
            parser.Event_Finish {},
        })
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        parser.record_expected(p, tokens = { ._Colon })

        testing.expect(t, parser.is_at(p, ._Identifier_Value))
        expect_events(t, p, {})
        if testing.expect_value(t, len(p.diagnostics), 1) {
            testing.expect_value(t, p.diagnostics[0], shared.Diagnostic_Expected { tokens = { ._Colon }, token_index = 0 })
        }
    }
}

// Expects the parser's events to be exactly `expected`
@(private="file")
expect_events :: proc(t: ^testing.T, p: ^parser.Parser, expected: []parser.Event, loc := #caller_location) {
    testing.expect_value(t, len(p.events), len(expected), loc)

    for i in 0..<min(len(p.events), len(expected)) {
        testing.expect_value(t, p.events[i], expected[i], loc)
    }
}
