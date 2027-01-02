package zen0__tests__driver

import "core:fmt"
import "core:testing"

@(test)
test_dump_tree :: proc(t: ^testing.T) {
    path: string

    // every node and token in source order, each token under the node that owns it, with the tokens' text quoted
    path = write_temp_source_file(t, "x := \"a\\tb\"\n")
    expect_run(t, { "--dump-tree", path }, 0, DECLARATION_DUMP, "")

    // a doc comment's position on the line of the node it documents (the file for `|^`)
    path = write_temp_source_file(t, "|^ file\n\n|> x\nx := 1 |< also x\n")
    expect_run(t, { "--dump-tree", path }, 0, DOCUMENTED_DUMP, "")

    // the dump to stdout, as well as the diagnostics to stderr
    path = write_temp_source_file(t, "x := 0b2\n")
    expect_run(t, { "--dump-tree", path }, 1, ERROR_DUMP, fmt.tprintf("%s:1:8: error: `2` isn't a binary digit\n    x := 0b2\n           ^\n", path))
}

// The dump of `x := "a\tb"` then a newline
@(private="file")
DECLARATION_DUMP :: `_File 1:1
  _Declaration 1:1
    _Name_Declared 1:1
      _Identifier_Value 1:1 "x"
    _Whitespace 1:2 " "
    _Colon 1:3 ":"
    _Equals 1:4 "="
    _Whitespace 1:5 " "
    _Literal_String 1:6
      _String_Opener 1:6 "\""
      _String_Text 1:7 "a\\tb"
      _String_Closer 1:11 "\""
  _Newline 1:12 "\n"
  _EOF 2:1 ""
`

// The dump of a file with a doc comment for the file and two for its declaration
@(private="file")
DOCUMENTED_DUMP :: `_File 1:1 docs 1:1
  _Comment_Doc_File 1:1 "|^ file"
  _Newline 1:8 "\n"
  _Newline 2:1 "\n"
  _Comment_Doc_Next 3:1 "|> x"
  _Newline 3:5 "\n"
  _Declaration 4:1 docs 3:1 4:8
    _Name_Declared 4:1
      _Identifier_Value 4:1 "x"
    _Whitespace 4:2 " "
    _Colon 4:3 ":"
    _Equals 4:4 "="
    _Whitespace 4:5 " "
    _Literal_Number 4:6
      _Number 4:6 "1"
  _Whitespace 4:7 " "
  _Comment_Doc_Prev 4:8 "|< also x"
  _Newline 4:17 "\n"
  _EOF 5:1 ""
`

// The dump of `x := 0b2` then a newline
@(private="file")
ERROR_DUMP :: `_File 1:1
  _Declaration 1:1
    _Name_Declared 1:1
      _Identifier_Value 1:1 "x"
    _Whitespace 1:2 " "
    _Colon 1:3 ":"
    _Equals 1:4 "="
    _Whitespace 1:5 " "
    _Literal_Number 1:6
      _Number 1:6 "0b2"
  _Newline 1:9 "\n"
  _EOF 2:1 ""
`
