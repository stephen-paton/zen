package zen0__tests__parser

import "core:strings"
import "core:testing"

import "../../src/parser"

@(test)
test_parse_nesting :: proc(t: ^testing.T) {
    // as deep as the limit allows, nothing is reported
    expect_prefix_chain(t, parser.NESTING_DEPTH_MAX - 1)

    // one level deeper, the operand past the limit is reported and skipped
    expect_prefix_chain(t, parser.NESTING_DEPTH_MAX)

    // and however deep, the parser doesn't run out of stack, and the next line still parses
    expect_prefix_chain(t, 20_000)

    // in a list, the skip ends at the `,`, so the list items after it still parse
    expect_prefix_chain(t, 2 * parser.NESTING_DEPTH_MAX, is_in_call = true)

    // inside a group, the expression past the limit starts at its first token, not at the newline before it
    expect_power_chain(t, 2 * parser.NESTING_DEPTH_MAX)

    // and nested procedures, which use the most stack per level, stay within the stack too (even in a debug build)
    expect_nested_procedures(t, 2 * parser.NESTING_DEPTH_MAX)
}

// Expects `x := ` then `count` `-`s then `1` (inside `f(` and `, b)` if `is_in_call`), then a line `y := 2`, to parse
// as a chain of prefix operations, with the operand past the limit (if any) skipped as an `_Error` node and reported
@(private="file")
expect_prefix_chain :: proc(t: ^testing.T, count: int, is_in_call := false, loc := #caller_location) {
    chain := strings.concatenate({ strings.repeat("- ", count, context.temp_allocator), "1" }, context.temp_allocator)
    value := is_in_call ? strings.concatenate({ "f(", chain, ", b)" }, context.temp_allocator) : chain
    src := strings.concatenate({ "x := ", value, "\ny := 2" }, context.temp_allocator)

    expected: [dynamic]ExpectedNode
    defer delete(expected)

    append(&expected, ExpectedNode { depth = 0, kind = ._File, text = src })
    append(&expected, ExpectedNode { depth = 1, kind = ._Declaration, text = src[:len("x := ") + len(value)] })
    append(&expected, ExpectedNode { depth = 2, kind = ._Name_Declared, text = "x" })

    // the tree depth of the chain's first node, and how many expressions are nested around it
    chain_depth := 2
    outer_count := 0

    if is_in_call {
        append(&expected, ExpectedNode { depth = 2, kind = ._Call, text = value })
        append(&expected, ExpectedNode { depth = 3, kind = ._Name_Referenced, text = "f" })
        append(&expected, ExpectedNode { depth = 3, kind = ._Argument, text = chain })

        chain_depth = 4
        outer_count = 1
    }

    completed_count := min(count, parser.NESTING_DEPTH_MAX - outer_count)

    for i in 0..<completed_count { append(&expected, ExpectedNode { depth = chain_depth + i, kind = ._Operation_Prefix_Arithmetic, text = chain[2 * i:] }) }

    expected_diagnostics: []ExpectedDiagnostic

    if count + outer_count < parser.NESTING_DEPTH_MAX { append(&expected, ExpectedNode { depth = chain_depth + count, kind = ._Literal_Number, text = "1" }) }
    else {
        append(&expected, ExpectedNode { depth = chain_depth + completed_count, kind = ._Error, text = chain[2 * completed_count:] })

        expected_diagnostics = { { message = "expression is nested too deeply", at = chain[2 * completed_count:2 * completed_count + 1] } }
    }

    if is_in_call {
        append(&expected, ExpectedNode { depth = 3, kind = ._Argument, text = "b" })
        append(&expected, ExpectedNode { depth = 4, kind = ._Name_Referenced, text = "b" })
    }

    append(&expected, ExpectedNode { depth = 1, kind = ._Declaration, text = "y := 2" })
    append(&expected, ExpectedNode { depth = 2, kind = ._Name_Declared, text = "y" })
    append(&expected, ExpectedNode { depth = 2, kind = ._Literal_Number, text = "2" })

    expect_file(t, src, expected[:], expected_diagnostics, loc)
}

// Expects `x := (` then `count` lines `1 **` then `1)`, then a line `y := 2`, to parse as a chain of `**` operations in
// a group, with the operand past the limit skipped as an `_Error` node and reported at its first token
@(private="file")
expect_power_chain :: proc(t: ^testing.T, count: int, loc := #caller_location) {
    chain := strings.concatenate({ strings.repeat("1 **\n", count, context.temp_allocator), "1" }, context.temp_allocator)
    src := strings.concatenate({ "x := (", chain, ")\ny := 2" }, context.temp_allocator)

    expected: [dynamic]ExpectedNode
    defer delete(expected)

    append(&expected, ExpectedNode { depth = 0, kind = ._File, text = src })
    append(&expected, ExpectedNode { depth = 1, kind = ._Declaration, text = src[:len("x := (") + len(chain) + 1] })
    append(&expected, ExpectedNode { depth = 2, kind = ._Name_Declared, text = "x" })
    append(&expected, ExpectedNode { depth = 2, kind = ._Group, text = src[len("x := "):len("x := (") + len(chain) + 1] })

    // the group's value is the second expression nested, and each `**` nests its right side once more (an operation is
    // completed even when its right side is past the limit)
    completed_count := parser.NESTING_DEPTH_MAX - 1

    for i in 0..<completed_count {
        append(&expected, ExpectedNode { depth = 3 + i, kind = ._Operation_Binary_Arithmetic, text = chain[5 * i:] })
        append(&expected, ExpectedNode { depth = 4 + i, kind = ._Literal_Number, text = "1" })
    }

    append(&expected, ExpectedNode { depth = 3 + completed_count, kind = ._Error, text = chain[5 * completed_count:] })

    append(&expected, ExpectedNode { depth = 1, kind = ._Declaration, text = "y := 2" })
    append(&expected, ExpectedNode { depth = 2, kind = ._Name_Declared, text = "y" })
    append(&expected, ExpectedNode { depth = 2, kind = ._Literal_Number, text = "2" })

    expect_file(t, src, expected[:], { { message = "expression is nested too deeply", at = "1" } }, loc)
}

// Expects `count` lines `x := () @do {` then `count` lines `}`, then a line `y := 2`, to parse as procedures each
// declared in the body of the one before, with the procedure past the limit skipped as an `_Error` node and reported
// at its first token
@(private="file")
expect_nested_procedures :: proc(t: ^testing.T, count: int, loc := #caller_location) {
    nest := strings.concatenate({ strings.repeat("x := () @do {\n", count, context.temp_allocator), strings.repeat("}\n", count, context.temp_allocator) }, context.temp_allocator)
    src := strings.concatenate({ nest, "y := 2" }, context.temp_allocator)

    expected: [dynamic]ExpectedNode
    defer delete(expected)

    append(&expected, ExpectedNode { depth = 0, kind = ._File, text = src })

    // each line is 14 bytes, and each procedure ends at its `}` (the closers come in the opposite order to the lines)
    completed_count := parser.NESTING_DEPTH_MAX

    for i in 0..<completed_count {
        declaration := src[14 * i:14 * count + 2 * (count - 1 - i) + 1]

        append(&expected, ExpectedNode { depth = 1 + 3 * i, kind = ._Declaration, text = declaration })
        append(&expected, ExpectedNode { depth = 2 + 3 * i, kind = ._Name_Declared, text = "x" })
        append(&expected, ExpectedNode { depth = 2 + 3 * i, kind = ._Literal_Procedure, text = declaration[len("x := "):] })
        append(&expected, ExpectedNode { depth = 3 + 3 * i, kind = ._Signature, text = "()" })
        append(&expected, ExpectedNode { depth = 3 + 3 * i, kind = ._Body, text = declaration[len("x := () "):] })
    }

    skipped := src[14 * completed_count:14 * count + 2 * (count - 1 - completed_count) + 1]

    append(&expected, ExpectedNode { depth = 1 + 3 * completed_count, kind = ._Declaration, text = skipped })
    append(&expected, ExpectedNode { depth = 2 + 3 * completed_count, kind = ._Name_Declared, text = "x" })
    append(&expected, ExpectedNode { depth = 2 + 3 * completed_count, kind = ._Error, text = skipped[len("x := "):] })

    append(&expected, ExpectedNode { depth = 1, kind = ._Declaration, text = "y := 2" })
    append(&expected, ExpectedNode { depth = 2, kind = ._Name_Declared, text = "y" })
    append(&expected, ExpectedNode { depth = 2, kind = ._Literal_Number, text = "2" })

    expect_file(t, src, expected[:], { { message = "expression is nested too deeply", at = "(" } }, loc)
}
