package zen0__tests__parser

import "core:testing"

@(test)
test_parse_procedure_newlines :: proc(t: ^testing.T) {
    // newlines between parameters and around commas mean nothing
    expect_file(t, "f :: (\n    a : I32,\n    b : I32,\n) -> I32 @do {\n    @return a\n}", {
        { depth = 0, kind = ._File, text = "f :: (\n    a : I32,\n    b : I32,\n) -> I32 @do {\n    @return a\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: (\n    a : I32,\n    b : I32,\n) -> I32 @do {\n    @return a\n}" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "(\n    a : I32,\n    b : I32,\n) -> I32 @do {\n    @return a\n}" },
        { depth = 3, kind = ._Signature, text = "(\n    a : I32,\n    b : I32,\n) -> I32" },
        { depth = 4, kind = ._Declaration, text = "a : I32" },
        { depth = 5, kind = ._Name_Declared, text = "a" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Declaration, text = "b : I32" },
        { depth = 5, kind = ._Name_Declared, text = "b" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return a\n}" },
        { depth = 4, kind = ._Return, text = "@return a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
    })

    expect_file(t, "f :: (\n    a : I32\n    , b : I32\n) @do {\n}", {
        { depth = 0, kind = ._File, text = "f :: (\n    a : I32\n    , b : I32\n) @do {\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: (\n    a : I32\n    , b : I32\n) @do {\n}" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "(\n    a : I32\n    , b : I32\n) @do {\n}" },
        { depth = 3, kind = ._Signature, text = "(\n    a : I32\n    , b : I32\n)" },
        { depth = 4, kind = ._Declaration, text = "a : I32" },
        { depth = 5, kind = ._Name_Declared, text = "a" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Declaration, text = "b : I32" },
        { depth = 5, kind = ._Name_Declared, text = "b" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n}" },
    })

    // `->` and `@do` may each begin the next line (each always follows what comes before it)
    expect_file(t, "f :: (\n    a : I32,\n)\n    -> I32\n    @do {\n    @return a\n}", {
        { depth = 0, kind = ._File, text = "f :: (\n    a : I32,\n)\n    -> I32\n    @do {\n    @return a\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: (\n    a : I32,\n)\n    -> I32\n    @do {\n    @return a\n}" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "(\n    a : I32,\n)\n    -> I32\n    @do {\n    @return a\n}" },
        { depth = 3, kind = ._Signature, text = "(\n    a : I32,\n)\n    -> I32" },
        { depth = 4, kind = ._Declaration, text = "a : I32" },
        { depth = 5, kind = ._Name_Declared, text = "a" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return a\n}" },
        { depth = 4, kind = ._Return, text = "@return a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
    })

    expect_file(t, "f :: (a : I32) -> I32\n@do {\n    @return a\n}", {
        { depth = 0, kind = ._File, text = "f :: (a : I32) -> I32\n@do {\n    @return a\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: (a : I32) -> I32\n@do {\n    @return a\n}" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "(a : I32) -> I32\n@do {\n    @return a\n}" },
        { depth = 3, kind = ._Signature, text = "(a : I32) -> I32" },
        { depth = 4, kind = ._Declaration, text = "a : I32" },
        { depth = 5, kind = ._Name_Declared, text = "a" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return a\n}" },
        { depth = 4, kind = ._Return, text = "@return a" },
        { depth = 5, kind = ._Name_Referenced, text = "a" },
    })

    // unless a blank line lies between, which ends the signature
    expect_file(t, "f :: (a : I32)\n\n    -> I32 @do {\n}", {
        { depth = 0, kind = ._File, text = "f :: (a : I32)\n\n    -> I32 @do {\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: (a : I32)" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Signature, text = "(a : I32)" },
        { depth = 3, kind = ._Declaration, text = "a : I32" },
        { depth = 4, kind = ._Name_Declared, text = "a" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 1, kind = ._Error, text = "-> I32 @do {\n}" },
    }, { { message = "expected a declaration, found `->`", at = "->" } })

    expect_file(t, "f :: (a : I32) -> I32\n\n@do {\n}", {
        { depth = 0, kind = ._File, text = "f :: (a : I32) -> I32\n\n@do {\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: (a : I32) -> I32" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Signature, text = "(a : I32) -> I32" },
        { depth = 3, kind = ._Declaration, text = "a : I32" },
        { depth = 4, kind = ._Name_Declared, text = "a" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Result, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 1, kind = ._Error, text = "@do {\n}" },
    }, { { message = "expected a declaration, found `@do`", at = "@do" } })

    // inside a group, newlines mean nothing anywhere
    expect_expression(t, "((\n    x : I32) -> I32\n\n    @do {\n})", {
        { depth = 0, kind = ._File, text = "((\n    x : I32) -> I32\n\n    @do {\n})" },
        { depth = 1, kind = ._Group, text = "((\n    x : I32) -> I32\n\n    @do {\n})" },
        { depth = 2, kind = ._Literal_Procedure, text = "(\n    x : I32) -> I32\n\n    @do {\n}" },
        { depth = 3, kind = ._Signature, text = "(\n    x : I32) -> I32" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n}" },
    })
}
