package zen0__tests__parser

import "core:testing"

@(test)
test_parse_signature :: proc(t: ^testing.T) {
    // a signature with no body is a value on its own (where one is allowed is decided after parsing)
    expect_expression(t, "(x : I32) -> I32", {
        { depth = 0, kind = ._File, text = "(x : I32) -> I32" },
        { depth = 1, kind = ._Signature, text = "(x : I32) -> I32" },
        { depth = 2, kind = ._Declaration, text = "x : I32" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._TypeAnnotation, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Result, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    })

    expect_expression(t, "(@mut counter : Counter)", {
        { depth = 0, kind = ._File, text = "(@mut counter : Counter)" },
        { depth = 1, kind = ._Signature, text = "(@mut counter : Counter)" },
        { depth = 2, kind = ._Declaration, text = "@mut counter : Counter" },
        { depth = 3, kind = ._Name_Declared, text = "counter" },
        { depth = 3, kind = ._TypeAnnotation, text = "Counter" },
        { depth = 4, kind = ._Name_Referenced, text = "Counter" },
    })

    expect_expression(t, "()", {
        { depth = 0, kind = ._File, text = "()" },
        { depth = 1, kind = ._Signature, text = "()" },
    })

    expect_expression(t, "(x : I32) -> _", {
        { depth = 0, kind = ._File, text = "(x : I32) -> _" },
        { depth = 1, kind = ._Signature, text = "(x : I32) -> _" },
        { depth = 2, kind = ._Declaration, text = "x : I32" },
        { depth = 3, kind = ._Name_Declared, text = "x" },
        { depth = 3, kind = ._TypeAnnotation, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Result, text = "_" },
        { depth = 3, kind = ._Infer, text = "_" },
    })

    expect_file(t, "Handler :: (key : Key) -> Bool", {
        { depth = 0, kind = ._File, text = "Handler :: (key : Key) -> Bool" },
        { depth = 1, kind = ._Declaration, text = "Handler :: (key : Key) -> Bool" },
        { depth = 2, kind = ._Name_Declared, text = "Handler" },
        { depth = 2, kind = ._Signature, text = "(key : Key) -> Bool" },
        { depth = 3, kind = ._Declaration, text = "key : Key" },
        { depth = 4, kind = ._Name_Declared, text = "key" },
        { depth = 4, kind = ._TypeAnnotation, text = "Key" },
        { depth = 5, kind = ._Name_Referenced, text = "Key" },
        { depth = 3, kind = ._Result, text = "Bool" },
        { depth = 4, kind = ._Name_Referenced, text = "Bool" },
    })

    // so it can be an argument (of a call, or of a type application such as `@.Proc[(key : Key) -> Bool]`)
    expect_expression(t, "f((x : I32) -> I32)", {
        { depth = 0, kind = ._File, text = "f((x : I32) -> I32)" },
        { depth = 1, kind = ._Call, text = "f((x : I32) -> I32)" },
        { depth = 2, kind = ._Name_Referenced, text = "f" },
        { depth = 2, kind = ._Argument, text = "(x : I32) -> I32" },
        { depth = 3, kind = ._Signature, text = "(x : I32) -> I32" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
    })

    // a line after it that begins with neither `->` nor `@do` is a line of its own
    expect_file(t, "f :: (a : I32)\ng :: b", {
        { depth = 0, kind = ._File, text = "f :: (a : I32)\ng :: b" },
        { depth = 1, kind = ._Declaration, text = "f :: (a : I32)" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Signature, text = "(a : I32)" },
        { depth = 3, kind = ._Declaration, text = "a : I32" },
        { depth = 4, kind = ._Name_Declared, text = "a" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 1, kind = ._Declaration, text = "g :: b" },
        { depth = 2, kind = ._Name_Declared, text = "g" },
        { depth = 2, kind = ._Name_Referenced, text = "b" },
    })

    // it is an operand like any other value, so an infix operator after it joins it to what follows
    expect_expression(t, "() + 1", {
        { depth = 0, kind = ._File, text = "() + 1" },
        { depth = 1, kind = ._Operation_Binary_Arithmetic, text = "() + 1" },
        { depth = 2, kind = ._Signature, text = "()" },
        { depth = 2, kind = ._Literal_Number, text = "1" },
    })
}
