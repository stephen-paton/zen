package zen0__tests__parser

import "core:testing"

@(test)
test_parse_type_application :: proc(t: ^testing.T) {
    // a type followed by `[` is applied to the arguments inside, and the result is a type
    expect_file(t, "xs : Slice[I32] = load()", {
        { depth = 0, kind = ._File, text = "xs : Slice[I32] = load()" },
        { depth = 1, kind = ._Declaration, text = "xs : Slice[I32] = load()" },
        { depth = 2, kind = ._Name_Declared, text = "xs" },
        { depth = 2, kind = ._TypeAnnotation, text = "Slice[I32]" },
        { depth = 3, kind = ._TypeApplication, text = "Slice[I32]" },
        { depth = 4, kind = ._Name_Referenced, text = "Slice" },
        { depth = 4, kind = ._Argument, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Call, text = "load()" },
        { depth = 3, kind = ._Name_Referenced, text = "load" },
    })

    expect_expression(t, "Map[Str, List[I32]]", {
        { depth = 0, kind = ._File, text = "Map[Str, List[I32]]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[Str, List[I32]]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "Str" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "List[I32]" },
        { depth = 3, kind = ._TypeApplication, text = "List[I32]" },
        { depth = 4, kind = ._Name_Referenced, text = "List" },
        { depth = 4, kind = ._Argument, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
    })

    expect_expression(t, "Array[Array[U8, 8], 8]", {
        { depth = 0, kind = ._File, text = "Array[Array[U8, 8], 8]" },
        { depth = 1, kind = ._TypeApplication, text = "Array[Array[U8, 8], 8]" },
        { depth = 2, kind = ._Name_Referenced, text = "Array" },
        { depth = 2, kind = ._Argument, text = "Array[U8, 8]" },
        { depth = 3, kind = ._TypeApplication, text = "Array[U8, 8]" },
        { depth = 4, kind = ._Name_Referenced, text = "Array" },
        { depth = 4, kind = ._Argument, text = "U8" },
        { depth = 5, kind = ._Name_Referenced, text = "U8" },
        { depth = 4, kind = ._Argument, text = "8" },
        { depth = 5, kind = ._Literal_Number, text = "8" },
        { depth = 2, kind = ._Argument, text = "8" },
        { depth = 3, kind = ._Literal_Number, text = "8" },
    })

    // the type may be reached through `.`, including a built-in one
    expect_expression(t, "std.Map[Str, I32]", {
        { depth = 0, kind = ._File, text = "std.Map[Str, I32]" },
        { depth = 1, kind = ._TypeApplication, text = "std.Map[Str, I32]" },
        { depth = 2, kind = ._MemberAccess, text = "std.Map" },
        { depth = 3, kind = ._Name_Referenced, text = "std" },
        { depth = 3, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "Str" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    })

    expect_expression(t, "@.Proc[(key : Key) -> Bool]", {
        { depth = 0, kind = ._File, text = "@.Proc[(key : Key) -> Bool]" },
        { depth = 1, kind = ._TypeApplication, text = "@.Proc[(key : Key) -> Bool]" },
        { depth = 2, kind = ._MemberAccess, text = "@.Proc" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "Proc" },
        { depth = 2, kind = ._Argument, text = "(key : Key) -> Bool" },
        { depth = 3, kind = ._Signature, text = "(key : Key) -> Bool" },
        { depth = 4, kind = ._Declaration, text = "key : Key" },
        { depth = 5, kind = ._Name_Declared, text = "key" },
        { depth = 5, kind = ._TypeAnnotation, text = "Key" },
        { depth = 6, kind = ._Name_Referenced, text = "Key" },
        { depth = 4, kind = ._Result, text = "Bool" },
        { depth = 5, kind = ._Name_Referenced, text = "Bool" },
    })

    expect_expression(t, "@.Proc[()]", {
        { depth = 0, kind = ._File, text = "@.Proc[()]" },
        { depth = 1, kind = ._TypeApplication, text = "@.Proc[()]" },
        { depth = 2, kind = ._MemberAccess, text = "@.Proc" },
        { depth = 3, kind = ._Name_Referenced, text = "@" },
        { depth = 3, kind = ._Name_Referenced, text = "Proc" },
        { depth = 2, kind = ._Argument, text = "()" },
        { depth = 3, kind = ._Signature, text = "()" },
    })

    // an argument may be any expression (whether it is known at compile time is decided after parsing)
    expect_expression(t, "Array[F32, count * 2]", {
        { depth = 0, kind = ._File, text = "Array[F32, count * 2]" },
        { depth = 1, kind = ._TypeApplication, text = "Array[F32, count * 2]" },
        { depth = 2, kind = ._Name_Referenced, text = "Array" },
        { depth = 2, kind = ._Argument, text = "F32" },
        { depth = 3, kind = ._Name_Referenced, text = "F32" },
        { depth = 2, kind = ._Argument, text = "count * 2" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "count * 2" },
        { depth = 4, kind = ._Name_Referenced, text = "count" },
        { depth = 4, kind = ._Literal_Number, text = "2" },
    })

    expect_expression(t, "Bits[0..<8]", {
        { depth = 0, kind = ._File, text = "Bits[0..<8]" },
        { depth = 1, kind = ._TypeApplication, text = "Bits[0..<8]" },
        { depth = 2, kind = ._Name_Referenced, text = "Bits" },
        { depth = 2, kind = ._Argument, text = "0..<8" },
        { depth = 3, kind = ._Range, text = "0..<8" },
        { depth = 4, kind = ._Literal_Number, text = "0" },
        { depth = 4, kind = ._Literal_Number, text = "8" },
    })

    expect_expression(t, "Array[F32, lookup(size)]", {
        { depth = 0, kind = ._File, text = "Array[F32, lookup(size)]" },
        { depth = 1, kind = ._TypeApplication, text = "Array[F32, lookup(size)]" },
        { depth = 2, kind = ._Name_Referenced, text = "Array" },
        { depth = 2, kind = ._Argument, text = "F32" },
        { depth = 3, kind = ._Name_Referenced, text = "F32" },
        { depth = 2, kind = ._Argument, text = "lookup(size)" },
        { depth = 3, kind = ._Call, text = "lookup(size)" },
        { depth = 4, kind = ._Name_Referenced, text = "lookup" },
        { depth = 4, kind = ._Argument, text = "size" },
        { depth = 5, kind = ._Name_Referenced, text = "size" },
    })

    // arguments may be named, after any positional ones
    expect_expression(t, "Map[Str, I32, hasher = Fnv]", {
        { depth = 0, kind = ._File, text = "Map[Str, I32, hasher = Fnv]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[Str, I32, hasher = Fnv]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "Str" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Argument, text = "hasher = Fnv" },
        { depth = 3, kind = ._Name_Referenced, text = "hasher" },
        { depth = 3, kind = ._Name_Referenced, text = "Fnv" },
    })

    expect_expression(t, "Grid[width = 4, height = 2, cell = U8]", {
        { depth = 0, kind = ._File, text = "Grid[width = 4, height = 2, cell = U8]" },
        { depth = 1, kind = ._TypeApplication, text = "Grid[width = 4, height = 2, cell = U8]" },
        { depth = 2, kind = ._Name_Referenced, text = "Grid" },
        { depth = 2, kind = ._Argument, text = "width = 4" },
        { depth = 3, kind = ._Name_Referenced, text = "width" },
        { depth = 3, kind = ._Literal_Number, text = "4" },
        { depth = 2, kind = ._Argument, text = "height = 2" },
        { depth = 3, kind = ._Name_Referenced, text = "height" },
        { depth = 3, kind = ._Literal_Number, text = "2" },
        { depth = 2, kind = ._Argument, text = "cell = U8" },
        { depth = 3, kind = ._Name_Referenced, text = "cell" },
        { depth = 3, kind = ._Name_Referenced, text = "U8" },
    })

    // a whole `_` argument is inferred, positional or named
    expect_expression(t, "Array[I32, _]", {
        { depth = 0, kind = ._File, text = "Array[I32, _]" },
        { depth = 1, kind = ._TypeApplication, text = "Array[I32, _]" },
        { depth = 2, kind = ._Name_Referenced, text = "Array" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Argument, text = "_" },
        { depth = 3, kind = ._Infer, text = "_" },
    })

    expect_expression(t, "Map[Str, I32, hasher = _]", {
        { depth = 0, kind = ._File, text = "Map[Str, I32, hasher = _]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[Str, I32, hasher = _]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "Str" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Argument, text = "hasher = _" },
        { depth = 3, kind = ._Name_Referenced, text = "hasher" },
        { depth = 3, kind = ._Infer, text = "_" },
    })

    // but a `_` inside an argument stays unsettled
    expect_expression(t, "Array[I32, _ + 1]", {
        { depth = 0, kind = ._File, text = "Array[I32, _ + 1]" },
        { depth = 1, kind = ._TypeApplication, text = "Array[I32, _ + 1]" },
        { depth = 2, kind = ._Name_Referenced, text = "Array" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Argument, text = "_ + 1" },
        { depth = 3, kind = ._Operation_Binary_Arithmetic, text = "_ + 1" },
        { depth = 4, kind = ._Unsettled_Blank, text = "_" },
        { depth = 4, kind = ._Literal_Number, text = "1" },
    })

    // a trailing comma is allowed, and so are no arguments at all (whether that is allowed is decided after parsing)
    expect_expression(t, "Map[Str, I32, ]", {
        { depth = 0, kind = ._File, text = "Map[Str, I32, ]" },
        { depth = 1, kind = ._TypeApplication, text = "Map[Str, I32, ]" },
        { depth = 2, kind = ._Name_Referenced, text = "Map" },
        { depth = 2, kind = ._Argument, text = "Str" },
        { depth = 3, kind = ._Name_Referenced, text = "Str" },
        { depth = 2, kind = ._Argument, text = "I32" },
        { depth = 3, kind = ._Name_Referenced, text = "I32" },
    })

    expect_expression(t, "Thing[]", {
        { depth = 0, kind = ._File, text = "Thing[]" },
        { depth = 1, kind = ._TypeApplication, text = "Thing[]" },
        { depth = 2, kind = ._Name_Referenced, text = "Thing" },
    })

    // an applied type is a type, so it constructs, takes `.` steps and can be applied again
    expect_file(t, "a := Array[I32, 3] { 1, 2, 3 }", {
        { depth = 0, kind = ._File, text = "a := Array[I32, 3] { 1, 2, 3 }" },
        { depth = 1, kind = ._Declaration, text = "a := Array[I32, 3] { 1, 2, 3 }" },
        { depth = 2, kind = ._Name_Declared, text = "a" },
        { depth = 2, kind = ._Construction, text = "Array[I32, 3] { 1, 2, 3 }" },
        { depth = 3, kind = ._TypeApplication, text = "Array[I32, 3]" },
        { depth = 4, kind = ._Name_Referenced, text = "Array" },
        { depth = 4, kind = ._Argument, text = "I32" },
        { depth = 5, kind = ._Name_Referenced, text = "I32" },
        { depth = 4, kind = ._Argument, text = "3" },
        { depth = 5, kind = ._Literal_Number, text = "3" },
        { depth = 3, kind = ._Literal_Brace, text = "{ 1, 2, 3 }" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "1" },
        { depth = 5, kind = ._Literal_Number, text = "1" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "2" },
        { depth = 5, kind = ._Literal_Number, text = "2" },
        { depth = 4, kind = ._Unsettled_BraceListItem, text = "3" },
        { depth = 5, kind = ._Literal_Number, text = "3" },
    })

    expect_expression(t, "Slice[I32].empty", {
        { depth = 0, kind = ._File, text = "Slice[I32].empty" },
        { depth = 1, kind = ._MemberAccess, text = "Slice[I32].empty" },
        { depth = 2, kind = ._TypeApplication, text = "Slice[I32]" },
        { depth = 3, kind = ._Name_Referenced, text = "Slice" },
        { depth = 3, kind = ._Argument, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Name_Referenced, text = "empty" },
    })

    expect_expression(t, "Slice[I32](x)", {
        { depth = 0, kind = ._File, text = "Slice[I32](x)" },
        { depth = 1, kind = ._Construction, text = "Slice[I32](x)" },
        { depth = 2, kind = ._TypeApplication, text = "Slice[I32]" },
        { depth = 3, kind = ._Name_Referenced, text = "Slice" },
        { depth = 3, kind = ._Argument, text = "I32" },
        { depth = 4, kind = ._Name_Referenced, text = "I32" },
        { depth = 2, kind = ._Group, text = "(x)" },
        { depth = 3, kind = ._Name_Referenced, text = "x" },
    })

    expect_expression(t, "Outer[A][B]", {
        { depth = 0, kind = ._File, text = "Outer[A][B]" },
        { depth = 1, kind = ._TypeApplication, text = "Outer[A][B]" },
        { depth = 2, kind = ._TypeApplication, text = "Outer[A]" },
        { depth = 3, kind = ._Name_Referenced, text = "Outer" },
        { depth = 3, kind = ._Argument, text = "A" },
        { depth = 4, kind = ._Name_Referenced, text = "A" },
        { depth = 2, kind = ._Argument, text = "B" },
        { depth = 3, kind = ._Name_Referenced, text = "B" },
    })
}
