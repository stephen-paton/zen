package zen0__tests__driver

import "core:fmt"
import "core:strings"
import "core:testing"

import "../../src/driver"
import "../../src/lexer"
import "../../src/shared"

@(test)
test_print_diagnostic :: proc(t: ^testing.T) {
    path: string

    // the location, the message, the source line, then `^` under where it points and `~` under the rest of its token
    path = write_temp_source_file(t, "|> orphan\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:1: error: doc comment has nothing to document\n    |> orphan\n    ^~~~~~~~~\n", path))

    // a diagnostic pointing inside its token
    path = write_temp_source_file(t, "x := 0b21\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:8: error: `2` isn't a binary digit\n    x := 0b21\n           ^~\n", path))

    // each diagnostic in order of where it points, whichever stage reported it (the parser's here before the lexer's)
    path = write_temp_source_file(t, "x :=\ny := 0b2\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:5: error: expected an expression, found a newline\n    x :=\n        ^\n%s:2:8: error: `2` isn't a binary digit\n    y := 0b2\n           ^\n", path, path))

    // columns count characters, not bytes
    path = write_temp_source_file(t, "x := \"ä\" + 0b2\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:14: error: `2` isn't a binary digit\n    x := \"ä\" + 0b2\n                 ^\n", path))

    // a tab counts as one column, and is copied into the caret line (before the caret and under the rest of the token)
    path = write_temp_source_file(t, "\tx := 0b2\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:9: error: `2` isn't a binary digit\n    \tx := 0b2\n    \t       ^\n", path))

    path = write_temp_source_file(t, "|> a\tb\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:1: error: doc comment has nothing to document\n    |> a\tb\n    ^~~~\t~\n", path))

    // a control character other than a tab shown as its control picture, one column wide
    path = write_temp_source_file(t, "|> a\x1b[31m\x00\x7f\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:1: error: doc comment has nothing to document\n    |> a␛[31m␀␡\n    ^~~~~~~~~~~\n", path))

    // a newline, or the end of the file, gets a lone `^` just past the line's last character
    path = write_temp_source_file(t, "x :=\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:5: error: expected an expression, found a newline\n    x :=\n        ^\n", path))

    path = write_temp_source_file(t, "x :=")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:5: error: expected an expression, found the end of the file\n    x :=\n        ^\n", path))

    // a `\r\n` line printed without its `\r`
    path = write_temp_source_file(t, "x :=\r\ny := 1\r\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:5: error: expected an expression, found a newline\n    x :=\n        ^\n", path))

    path = write_temp_source_file(t, "|> orphan\r\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:1:1: error: doc comment has nothing to document\n    |> orphan\n    ^~~~~~~~~\n", path))

    // a diagnostic on a later line
    path = write_temp_source_file(t, "x := 1\n)\n")
    expect_run(t, { path }, 1, "", fmt.tprintf("%s:2:1: error: `)` has no opening `(`\n    )\n    ^\n", path))

    // the end of a file that ends with a newline, on the empty line after it (no source reaches it today, so the
    // diagnostic is made by hand)
    src := "x :=\n"

    token_list, lexer_diagnostics := lexer.lex_all(src)
    defer delete(token_list)
    defer delete(lexer_diagnostics)

    line_starts := driver.find_line_starts(src)
    defer delete(line_starts)

    output := strings.builder_make()
    defer strings.builder_destroy(&output)

    source_file := driver.SourceFile { path = "main.zen", src = src, token_list = token_list[:], line_starts = line_starts[:] }
    end_of_file := shared.Diagnostic_Expected { categories = { ._Expression }, token_index = shared.TokenIndex(len(token_list) - 1) }

    driver.print_diagnostic(strings.to_writer(&output), source_file, end_of_file)

    testing.expect_value(t, strings.to_string(output), "main.zen:2:1: error: expected an expression, found the end of the file\n    \n    ^\n")
}
