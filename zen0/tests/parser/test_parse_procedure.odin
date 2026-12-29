package zen0__tests__parser

import "core:testing"

@(test)
test_parse_procedure :: proc(t: ^testing.T) {
    // a procedure literal holds its signature (its parameters, each a declaration, then any result), then its body
    expect_file(t, "square :: (x : I32) -> I32 @do {\n    @return x * x\n}", {
        { depth = 0, kind = ._File, text = "square :: (x : I32) -> I32 @do {\n    @return x * x\n}" },
        { depth = 1, kind = ._Declaration, text = "square :: (x : I32) -> I32 @do {\n    @return x * x\n}" },
        { depth = 2, kind = ._Name_Declared, text = "square" },
        { depth = 2, kind = ._Literal_Procedure, text = "(x : I32) -> I32 @do {\n    @return x * x\n}" },
        { depth = 3, kind = ._Signature, text = "(x : I32) -> I32" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return x * x\n}" },
        { depth = 4, kind = ._Return, text = "@return x * x" },
        { depth = 5, kind = ._Operation_Binary_Arithmetic, text = "x * x" },
        { depth = 6, kind = ._Name_Referenced, text = "x" },
        { depth = 6, kind = ._Name_Referenced, text = "x" },
    })

    expect_file(t, "lerp :: (a : F32, b : F32, t : F32) -> F32 @do {\n    @return a + (b - a) * t\n}", {
        { depth = 0, kind = ._File, text = "lerp :: (a : F32, b : F32, t : F32) -> F32 @do {\n    @return a + (b - a) * t\n}" },
        { depth = 1, kind = ._Declaration, text = "lerp :: (a : F32, b : F32, t : F32) -> F32 @do {\n    @return a + (b - a) * t\n}" },
        { depth = 2, kind = ._Name_Declared, text = "lerp" },
        { depth = 2, kind = ._Literal_Procedure, text = "(a : F32, b : F32, t : F32) -> F32 @do {\n    @return a + (b - a) * t\n}" },
        { depth = 3, kind = ._Signature, text = "(a : F32, b : F32, t : F32) -> F32" },
        { depth = 4, kind = ._Declaration, text = "a : F32" },
        { depth = 5, kind = ._Name_Declared, text = "a" },
        { depth = 5, kind = ._TypeAnnotation, text = "F32" },
        { depth = 6, kind = ._Name_Referenced, text = "F32" },
        { depth = 4, kind = ._Declaration, text = "b : F32" },
        { depth = 5, kind = ._Name_Declared, text = "b" },
        { depth = 5, kind = ._TypeAnnotation, text = "F32" },
        { depth = 6, kind = ._Name_Referenced, text = "F32" },
        { depth = 4, kind = ._Declaration, text = "t : F32" },
        { depth = 5, kind = ._Name_Declared, text = "t" },
        { depth = 5, kind = ._TypeAnnotation, text = "F32" },
        { depth = 6, kind = ._Name_Referenced, text = "F32" },
        { depth = 4, kind = ._Result, text = "F32" },
        { depth = 5, kind = ._Name_Referenced, text = "F32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return a + (b - a) * t\n}" },
        { depth = 4, kind = ._Return, text = "@return a + (b - a) * t" },
        { depth = 5, kind = ._Operation_Binary_Arithmetic, text = "a + (b - a) * t" },
        { depth = 6, kind = ._Name_Referenced, text = "a" },
        { depth = 6, kind = ._Operation_Binary_Arithmetic, text = "(b - a) * t" },
        { depth = 7, kind = ._Group, text = "(b - a)" },
        { depth = 8, kind = ._Operation_Binary_Arithmetic, text = "b - a" },
        { depth = 9, kind = ._Name_Referenced, text = "b" },
        { depth = 9, kind = ._Name_Referenced, text = "a" },
        { depth = 7, kind = ._Name_Referenced, text = "t" },
    })

    // with no `->`, it has no result
    expect_file(t, "reset :: (@mut counter : Counter) @do {\n    counter.value = 0\n}", {
        { depth = 0, kind = ._File, text = "reset :: (@mut counter : Counter) @do {\n    counter.value = 0\n}" },
        { depth = 1, kind = ._Declaration, text = "reset :: (@mut counter : Counter) @do {\n    counter.value = 0\n}" },
        { depth = 2, kind = ._Name_Declared, text = "reset" },
        { depth = 2, kind = ._Literal_Procedure, text = "(@mut counter : Counter) @do {\n    counter.value = 0\n}" },
        { depth = 3, kind = ._Signature, text = "(@mut counter : Counter)" },
        { depth = 4, kind = ._Declaration, text = "@mut counter : Counter" },
        { depth = 5, kind = ._Name_Declared, text = "counter" },
        { depth = 5, kind = ._TypeAnnotation, text = "Counter" },
        { depth = 6, kind = ._Name_Referenced, text = "Counter" },
        { depth = 3, kind = ._Body, text = "@do {\n    counter.value = 0\n}" },
        { depth = 4, kind = ._Assignment, text = "counter.value = 0" },
        { depth = 5, kind = ._MemberAccess, text = "counter.value" },
        { depth = 6, kind = ._Name_Referenced, text = "counter" },
        { depth = 6, kind = ._Name_Referenced, text = "value" },
        { depth = 5, kind = ._Literal_Number, text = "0" },
    })

    expect_file(t, "tick :: () @do {\n    @return\n}", {
        { depth = 0, kind = ._File, text = "tick :: () @do {\n    @return\n}" },
        { depth = 1, kind = ._Declaration, text = "tick :: () @do {\n    @return\n}" },
        { depth = 2, kind = ._Name_Declared, text = "tick" },
        { depth = 2, kind = ._Literal_Procedure, text = "() @do {\n    @return\n}" },
        { depth = 3, kind = ._Signature, text = "()" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return\n}" },
        { depth = 4, kind = ._Return, text = "@return" },
    })

    // a trailing comma is allowed
    expect_file(t, "f :: (a : I32, ) @do {\n}", {
        { depth = 0, kind = ._File, text = "f :: (a : I32, ) @do {\n}" },
        { depth = 1, kind = ._Declaration, text = "f :: (a : I32, ) @do {\n}" },
        { depth = 2, kind = ._Name_Declared, text = "f" },
        { depth = 2, kind = ._Literal_Procedure, text = "(a : I32, ) @do {\n}" },
        { depth = 3, kind = ._Signature, text = "(a : I32, )" },
        { depth = 4, kind = ._Declaration, text = "a : I32" },
        { depth = 5, kind = ._Name_Declared, text = "a" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n}" },
    })

    // a procedure literal is a value, so it can be an argument
    expect_expression(t, "sort_by(xs, (a : I32, b : I32) -> Bool @do {\n    @return a < b\n})", {
        { depth = 0, kind = ._File, text = "sort_by(xs, (a : I32, b : I32) -> Bool @do {\n    @return a < b\n})" },
        { depth = 1, kind = ._Call, text = "sort_by(xs, (a : I32, b : I32) -> Bool @do {\n    @return a < b\n})" },
        { depth = 2, kind = ._Name_Referenced, text = "sort_by" },
        { depth = 2, kind = ._Argument, text = "xs" },
        { depth = 3, kind = ._Name_Referenced, text = "xs" },
        { depth = 2, kind = ._Argument, text = "(a : I32, b : I32) -> Bool @do {\n    @return a < b\n}" },
        { depth = 3, kind = ._Literal_Procedure, text = "(a : I32, b : I32) -> Bool @do {\n    @return a < b\n}" },
        { depth = 4, kind = ._Signature, text = "(a : I32, b : I32) -> Bool" },
        { depth = 5, kind = ._Declaration, text = "a : I32" },
        { depth = 6, kind = ._Name_Declared, text = "a" },
        { depth = 6, kind = ._TypeAnnotation, text = "I32" },
        { depth = 7, kind = ._Name_Referenced, text = "I32" },
        { depth = 5, kind = ._Declaration, text = "b : I32" },
        { depth = 6, kind = ._Name_Declared, text = "b" },
        { depth = 6, kind = ._TypeAnnotation, text = "I32" },
        { depth = 7, kind = ._Name_Referenced, text = "I32" },
        { depth = 5, kind = ._Result, text = "Bool" },
        { depth = 6, kind = ._Name_Referenced, text = "Bool" },
        { depth = 4, kind = ._Body, text = "@do {\n    @return a < b\n}" },
        { depth = 5, kind = ._Return, text = "@return a < b" },
        { depth = 6, kind = ._Operation_Binary_Comparison, text = "a < b" },
        { depth = 7, kind = ._Name_Referenced, text = "a" },
        { depth = 7, kind = ._Name_Referenced, text = "b" },
    })

    // or the value of a variable, or inside a group
    expect_expression(t, "@block {\n    @mut on_tick := (n : U32) @do {\n    }\n}", {
        { depth = 0, kind = ._File, text = "@block {\n    @mut on_tick := (n : U32) @do {\n    }\n}" },
        { depth = 1, kind = ._Block, text = "@block {\n    @mut on_tick := (n : U32) @do {\n    }\n}" },
        { depth = 2, kind = ._Declaration, text = "@mut on_tick := (n : U32) @do {\n    }" },
        { depth = 3, kind = ._Name_Declared, text = "on_tick" },
        { depth = 3, kind = ._Literal_Procedure, text = "(n : U32) @do {\n    }" },
        { depth = 4, kind = ._Signature, text = "(n : U32)" },
        { depth = 5, kind = ._Declaration, text = "n : U32" },
        { depth = 6, kind = ._Name_Declared, text = "n" },
        { depth = 6, kind = ._TypeAnnotation, text = "U32" },
        { depth = 7, kind = ._Name_Referenced, text = "U32" },
        { depth = 4, kind = ._Body, text = "@do {\n    }" },
    })

    expect_expression(t, "((x : I32) -> I32 @do {\n    @return x\n})", {
        { depth = 0, kind = ._File, text = "((x : I32) -> I32 @do {\n    @return x\n})" },
        { depth = 1, kind = ._Group, text = "((x : I32) -> I32 @do {\n    @return x\n})" },
        { depth = 2, kind = ._Literal_Procedure, text = "(x : I32) -> I32 @do {\n    @return x\n}" },
        { depth = 3, kind = ._Signature, text = "(x : I32) -> I32" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return x\n}" },
        { depth = 4, kind = ._Return, text = "@return x" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
    })

    // and it takes postfix steps like any other value
    expect_expression(t, "(x : I32) -> I32 @do {\n    @return x\n}(5)", {
        { depth = 0, kind = ._File, text = "(x : I32) -> I32 @do {\n    @return x\n}(5)" },
        { depth = 1, kind = ._Call, text = "(x : I32) -> I32 @do {\n    @return x\n}(5)" },
        { depth = 2, kind = ._Literal_Procedure, text = "(x : I32) -> I32 @do {\n    @return x\n}" },
        { depth = 3, kind = ._Signature, text = "(x : I32) -> I32" },
        { depth = 4, kind = ._Declaration, text = "x : I32" },
        { depth = 5, kind = ._Name_Declared, text = "x" },
        { depth = 5, kind = ._TypeAnnotation, text = "I32" },
        { depth = 6, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Result, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Body, text = "@do {\n    @return x\n}" },
        { depth = 4, kind = ._Return, text = "@return x" },
        { depth = 5, kind = ._Name_Referenced, text = "x" },
        { depth = 2, kind = ._Argument, text = "5" },
        { depth = 3, kind = ._Literal_Number, text = "5" },
    })

    // a parameter is a declaration, so one with a value parses (whether defaults are allowed is decided after parsing)
    expect_expression(t, "(x : I32 = 4) @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32 = 4) @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32 = 4) @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32 = 4)" },
        { depth = 3, kind = ._Declaration, text = "x : I32 = 4" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Literal_Number, text = "4" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    })

    // a whole `_` result is an inferred type, as a whole `_` type is in a declaration
    expect_expression(t, "(x : I32) -> _ @do {\n}", {
        { depth = 0, kind = ._File, text = "(x : I32) -> _ @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(x : I32) -> _ @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(x : I32) -> _" },
        { depth = 3, kind = ._Declaration, text = "x : I32" },
        { depth = 4, kind = ._Name_Declared, text = "x" },
        { depth = 4, kind = ._TypeAnnotation, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 3, kind = ._Result, text = "_" },
        { depth = 4, kind = ._Infer, text = "_" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    })

    // a type identifier is a name too
    expect_expression(t, "(T : Type) @do {\n}", {
        { depth = 0, kind = ._File, text = "(T : Type) @do {\n}" },
        { depth = 1, kind = ._Literal_Procedure, text = "(T : Type) @do {\n}" },
        { depth = 2, kind = ._Signature, text = "(T : Type)" },
        { depth = 3, kind = ._Declaration, text = "T : Type" },
        { depth = 4, kind = ._Name_Declared, text = "T" },
        { depth = 4, kind = ._TypeAnnotation, text = "Type" },
        { depth = 5, kind = ._Name_Referenced, text = "Type" },
        { depth = 2, kind = ._Body, text = "@do {\n}" },
    })
}
