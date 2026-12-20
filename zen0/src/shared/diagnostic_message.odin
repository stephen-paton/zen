package zen0__shared

import "core:strings"

// The text of `diagnostic`, for display (allocated with `allocator`, and owned by the caller)
//
// A `Diagnostic_Expected` lists its categories and then its tokens, each in the order of their enum, and ends with what was found (so "expected a type, `:` or `=`, found `}`")
//
// What was found is quoted from `src`, except a newline or the end of the file, which are described
diagnostic_message :: proc(diagnostic: Diagnostic, src: string, token_list: []Token, allocator := context.allocator) -> (message: string) {
    switch variant in diagnostic {
        case Diagnostic_Expected:
            descriptions: [len(ExpectedCategory) + len(TokenKind)]string
            
            count := 0

            for category in variant.categories {
                descriptions[count] = expected_category_description(category)
                count += 1
            }

            for kind in variant.tokens {
                descriptions[count] = token_kind_description(kind)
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

            found := token_list[variant.token_index]

            if found.kind == ._Newline || found.kind == ._EOF { strings.write_string(&builder, token_kind_description(found.kind)) }
            else {
                strings.write_string(&builder, "`")
                strings.write_string(&builder, token_text(src, found))
                strings.write_string(&builder, "`")
            }

            message = strings.to_string(builder)
        case Diagnostic_DocOrphan:
            message = strings.clone("doc comment has nothing to document", allocator)
        case Diagnostic_DocFileLate:
            message = strings.clone("a file doc comment must come before the first item", allocator)
    }

    return
}
