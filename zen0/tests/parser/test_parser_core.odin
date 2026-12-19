package zen0__tests__parser

import "core:testing"

import "../../src/parser"

@(test)
test_parser_core :: proc(t: ^testing.T) {
    {
        fixture := make_fixture("")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        testing.expect(t, parser.at(p, ._EOF))
        expect_events(t, p, {})
    }

    {
        fixture := make_fixture("a |- c\n B")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        testing.expect(t, parser.at(p, ._Identifier_Value))
        parser.bump(p)
        testing.expect(t, parser.at(p, ._Newline))
        parser.bump(p)
        testing.expect(t, parser.at(p, ._Identifier_Type))
        parser.bump(p)
        testing.expect(t, parser.at(p, ._EOF))

        expect_events(t, p, { parser.EventToken {}, parser.EventToken {}, parser.EventToken {} })
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        m := parser.start(p)
        parser.bump(p)
        _ = parser.complete(p, m, ._File)

        expect_events(t, p, {
            parser.EventStart { kind = ._File },
            parser.EventToken {},
            parser.EventFinish {},
        })
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        m := parser.start(p)
        parser.abandon(p, m)

        expect_events(t, p, {})
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        m := parser.start(p)
        parser.bump(p)
        parser.abandon(p, m)

        expect_events(t, p, {
            parser.EventTombstone {},
            parser.EventToken {},
        })
    }

    {
        fixture := make_fixture("a b")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        inner := parser.start(p)
        parser.bump(p)
        inner_done := parser.complete(p, inner, ._Declaration)

        outer := parser.precede(p, inner_done)
        parser.bump(p)
        _ = parser.complete(p, outer, ._File)

        expect_events(t, p, {
            parser.EventStart { kind = ._Declaration, forward_parent_distance = 3 },
            parser.EventToken {},
            parser.EventFinish {},
            parser.EventStart { kind = ._File },
            parser.EventToken {},
            parser.EventFinish {},
        })
    }

    {
        fixture := make_fixture("a")
        defer delete_fixture(&fixture)
        p := &fixture.parser

        parser.error(p, "expected thing")

        testing.expect(t, parser.at(p, ._Identifier_Value))
        expect_events(t, p, { parser.EventError { message = "expected thing" } })
    }
}
