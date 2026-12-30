package zen0__tests__parser

import "core:testing"

@(test)
test_parse_loop_exit :: proc(t: ^testing.T) {
    expect_expression(t, "@block {\n    @loop @do {\n        @if done @do { @break }\n        @if skip @do { @continue }\n        step()\n    }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @loop @do {\n        @if done @do { @break }\n        @if skip @do { @continue }\n        step()\n    }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @loop @do {\n        @if done @do { @break }\n        @if skip @do { @continue }\n        step()\n    }\n}" },
        { depth = 2, kind = ._Loop_Bare, text = "@loop @do {\n        @if done @do { @break }\n        @if skip @do { @continue }\n        step()\n    }" },
        { depth = 3, kind = ._Body, text = "@do {\n        @if done @do { @break }\n        @if skip @do { @continue }\n        step()\n    }" },
        { depth = 4, kind = ._If, text = "@if done @do { @break }" },
        { depth = 5, kind = ._Branch_If, text = "@if done @do { @break }" },
        { depth = 6, kind = ._Name_Referenced, text = "done" },
        { depth = 6, kind = ._Body, text = "@do { @break }" },
        { depth = 7, kind = ._Break, text = "@break" },
        { depth = 4, kind = ._If, text = "@if skip @do { @continue }" },
        { depth = 5, kind = ._Branch_If, text = "@if skip @do { @continue }" },
        { depth = 6, kind = ._Name_Referenced, text = "skip" },
        { depth = 6, kind = ._Body, text = "@do { @continue }" },
        { depth = 7, kind = ._Continue, text = "@continue" },
        { depth = 4, kind = ._Call, text = "step()" },
        { depth = 5, kind = ._Name_Referenced, text = "step" },
    })

    // a label after the keyword names the loop to leave or to continue
    expect_expression(t, "$_rows @loop @do { @loop @do { @break $_rows } }", {
        { depth = 0, kind = ._File, text = "$_rows @loop @do { @loop @do { @break $_rows } }" },
        { depth = 1, kind = ._Loop_Bare, text = "$_rows @loop @do { @loop @do { @break $_rows } }" },
        { depth = 2, kind = ._Label_Declared, text = "$_rows" },
        { depth = 2, kind = ._Body, text = "@do { @loop @do { @break $_rows } }" },
        { depth = 3, kind = ._Loop_Bare, text = "@loop @do { @break $_rows }" },
        { depth = 4, kind = ._Body, text = "@do { @break $_rows }" },
        { depth = 5, kind = ._Break, text = "@break $_rows" },
        { depth = 6, kind = ._Label_Referenced, text = "$_rows" },
    })

    expect_expression(t, "$_rows @loop @do { @continue $_rows }", {
        { depth = 0, kind = ._File, text = "$_rows @loop @do { @continue $_rows }" },
        { depth = 1, kind = ._Loop_Bare, text = "$_rows @loop @do { @continue $_rows }" },
        { depth = 2, kind = ._Label_Declared, text = "$_rows" },
        { depth = 2, kind = ._Body, text = "@do { @continue $_rows }" },
        { depth = 3, kind = ._Continue, text = "@continue $_rows" },
        { depth = 4, kind = ._Label_Referenced, text = "$_rows" },
    })

    // an exit may leave a block whose value is being used (so `n` is never declared on that path)
    expect_expression(t, "@block {\n    n := @if ok @do { @give v } @else @do { @continue }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    n := @if ok @do { @give v } @else @do { @continue }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    n := @if ok @do { @give v } @else @do { @continue }\n}" },
        { depth = 2, kind = ._Declaration, text = "n := @if ok @do { @give v } @else @do { @continue }" },
        { depth = 3, kind = ._Name_Declared, text = "n" },
        { depth = 3, kind = ._If, text = "@if ok @do { @give v } @else @do { @continue }" },
        { depth = 4, kind = ._Branch_If, text = "@if ok @do { @give v }" },
        { depth = 5, kind = ._Name_Referenced, text = "ok" },
        { depth = 5, kind = ._Body, text = "@do { @give v }" },
        { depth = 6, kind = ._Give, text = "@give v" },
        { depth = 7, kind = ._Name_Referenced, text = "v" },
        { depth = 4, kind = ._Branch_If, text = "@else @do { @continue }" },
        { depth = 5, kind = ._Body, text = "@do { @continue }" },
        { depth = 6, kind = ._Continue, text = "@continue" },
    })
}
