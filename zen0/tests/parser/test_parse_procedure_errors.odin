package zen0__tests__parser

import "core:testing"

@(test)
test_parse_procedure_errors :: proc(t: ^testing.T) {
    // a result written without `->` is reported, and the body still parses
    expect_expression(t, "(x : I32) I32 @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32) I32 @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32) I32 @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32)" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Error, text = "I32" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected `->` or `@do`, found `I32`", at = "I32" } })

    // and with no body after it, it is still a procedure literal in error
    expect_expression(t, "(x : I32) I32", {
        { depth = 0, kind = ._File, text = "(x : I32) I32" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32) I32" },
        { depth = 2, kind = ._Signature, text = "(x : I32)" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Error, text = "I32" },
    }, { { message = "expected `->` or `@do`, found `I32`", at = "I32" } })

    // a body written without `@do` is reported where it begins, as is anything else after a value result
    expect_expression(t, "(x : I32) {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32) {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32) {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32)" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Error, text = "{\n}" },
    }, { { message = "expected `->` or `@do`, found `{`", at = "{" } })

    expect_expression(t, "(x : I32) -> n 5 @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32) -> n 5 @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32) -> n 5 @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32) -> n" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Result, text = "n" },
        { depth = 4, kind = ._Name_Referenced, text = "n" },
        { depth = 2, kind = ._Error, text = "5" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected `@do`, found `5`", at = "5" } })

    // a `->` needs a type after it
    expect_expression(t, "(x : I32) -> @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32) -> @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32) -> @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32) ->" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected a type, found `@do`", at = "@do" } })

    expect_expression(t, "(x : I32) -> ..<5 @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32) -> ..<5 @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32) -> ..<5 @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32) -> ..<5" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Error, text = "..<5" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected a type, found `..<`", at = "..<" } })

    // anything that isn't a declaration is reported where a parameter should be, and the body still parses
    expect_expression(t, "(x : I32, 5) @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32, 5) @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32, 5) @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32, 5)" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Error, text = "5" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected a parameter, found `5`", at = "5" } })

    expect_expression(t, "(x : I32,, y : I32) @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32,, y : I32) @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32,, y : I32) @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32,, y : I32)" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Declaration, text = "y : I32" },
        { depth = 4, kind = ._Name_Declared, text = "y" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected a parameter, found `,`", at = "," } })

    expect_expression(t, "(@mut) @do {\n}", {
        { depth = 0, kind = ._File, text = "(@mut) @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(@mut) @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(@mut)" },
        { depth = 3, kind = ._Declaration, text = "@mut" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected a name, found `)`", at = ")" } })

    expect_expression(t, "(@mut 5 : I32) @do {\n}", {
        { depth = 0, kind = ._File, text = "(@mut 5 : I32) @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(@mut 5 : I32) @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(@mut 5 : I32)" },
        { depth = 3, kind = ._Declaration, text = "@mut 5 : I32" },
        { depth = 4, kind = ._Error, text = "5 : I32" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected a name, found `5`", at = "5" } })

    // a missing comma between parameters
    expect_expression(t, "(x : I32 @mut y : I32) @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32 @mut y : I32) @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32 @mut y : I32) @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32 @mut y : I32)" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Error, text = "@mut y : I32" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    }, { { message = "expected `,` or `)`, found `@mut`", at = "@mut" } })

    // a missing `)` is reported at the enclosing `}`, so the block still closes
    expect_expression(t, "@block {\n    f := (\n        x : I32\n    @return\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    f := (\n        x : I32\n    @return\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    f := (\n        x : I32\n    @return\n}" },
        { depth = 2, kind = ._Declaration, text = "f := (\n        x : I32\n    @return" },
        { depth = 3, kind = ._Name_Declared, text = "f" },
        { depth = 3, kind = ._Signature, text = "(\n        x : I32\n    @return" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Error, text = "@return" },
    }, { { message = "expected `,` or `)`, found `@return`", at = "@return" }, { message = "expected `)`, found `}`", at = "}" } })

    // a `(` is a group unless what follows it says it is a signature, so a parameter missing its `:` is reported
    // inside a group
    expect_expression(t, "(x I32) -> I32 @do {\n}", {
        { depth = 0, kind = ._File, text = "(x I32) -> I32 @do {\n}" },
        { depth = 1, kind = ._Group, text = "(x I32)" },
        { depth = 2, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Error, text = "I32" },
    }, { { message = "expected `)`, found `I32`", at = "I32" } })
}
