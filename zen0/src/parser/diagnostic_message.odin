package zen0__parser

import "core:strings"

import "../lexer"

// The text of `diagnostic`, for display (allocated with `allocator`, and owned by the caller)
//
// A `Problem_Expected` lists its categories and then its tokens, each in the order of their enum, and ends with what was found (so "expected a type, `:` or `=`, found `}`")
//
// What was found is quoted from `src`, except a newline or the end of the file, which are described
diagnostic_message :: proc(diagnostic: Diagnostic, src: string, token_list: []lexer.Token, allocator := context.allocator) -> (message: string) {
    switch problem in diagnostic.problem {
        case Problem_Expected:
            descriptions: [len(ExpectedCategory) + len(lexer.TokenKind)]string
            
            count := 0

            for category in problem.categories {
                descriptions[count] = expected_category_description(category)
                count += 1
            }

            for kind in problem.tokens {
                descriptions[count] = lexer.token_kind_description(kind)
                count += 1
            }

            assert(count > 0, "expected nothing")

            builder := strings.builder_make(allocator)

            strings.write_string(&builder, "expected ")

            for description, i in descriptions[:count] {
                if i == count - 1 && i > 0 { strings.write_string(&builder, " or ") }
                else if i > 0 { strings.write_string(&builder, ", ") }

                strings.write_string(&builder, description)
            }

            strings.write_string(&builder, ", found ")

            found := token_list[diagnostic.token_index]

            if found.kind == ._Newline || found.kind == ._EOF { strings.write_string(&builder, lexer.token_kind_description(found.kind)) }
            else {
                strings.write_string(&builder, "`")
                strings.write_string(&builder, lexer.token_text(src, found))
                strings.write_string(&builder, "`")
            }

            message = strings.to_string(builder)
        case Problem_DocOrphan:
            message = strings.clone("doc comment has nothing to document", allocator)
        case Problem_DocFileLate:
            message = strings.clone("a file doc comment must come before the first item", allocator)
    }

    return
}
