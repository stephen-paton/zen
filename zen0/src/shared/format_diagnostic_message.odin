package zen0__shared

import "core:strings"
import "core:unicode/utf8"

// Formats the message for `diagnostic`
//
// A `Diagnostic_Expected` lists its categories and then its tokens, each in the order of their enum, and ends with what
// was found (for example "expected a type, `:` or `=`, found `}`")
//
// What was found is quoted from `src` (except a newline or the end of the file, which are described instead)
//
// A missing digit's message quotes what comes directly before it (the prefix, `x`, `p`, or `p` and its sign), as in
// "expected a hex digit after `0h`"
//
// A string escape diagnostic quotes the escape it points at
//
// `message` must be freed by `allocator`
format_diagnostic_message :: proc(diagnostic: Diagnostic, src: string, token_list: []Token, allocator := context.allocator) -> (message: string) {
    switch variant in diagnostic {
        case Diagnostic_Expected:
            count := card(variant.categories) + card(variant.tokens)

            ensure(count > 0, "expected nothing")

            builder := strings.builder_make(allocator)

            strings.write_string(&builder, "expected ")

            written := 0

            for category in variant.categories {
                if written == count - 1 && written > 0 { strings.write_string(&builder, " or ") }
                else if written > 0 { strings.write_string(&builder, ", ") }

                strings.write_string(&builder, get_expected_category_description(category))

                written += 1
            }

            for kind in variant.tokens {
                if written == count - 1 && written > 0 { strings.write_string(&builder, " or ") }
                else if written > 0 { strings.write_string(&builder, ", ") }

                write_token_kind_text(&builder, kind)

                written += 1
            }

            strings.write_string(&builder, ", found ")

            found := token_list[variant.token_index]

            if found.kind == ._Newline || found.kind == ._EOF { write_token_kind_text(&builder, found.kind) }
            else {
                strings.write_string(&builder, "`")
                strings.write_string(&builder, slice_token_text(src, token_list, variant.token_index))
                strings.write_string(&builder, "`")
            }

            message = strings.to_string(builder)
        case Diagnostic_DocOrphan:
            message = strings.clone("doc comment has nothing to document", allocator)
        case Diagnostic_DocFileLate:
            message = strings.clone("a file doc comment must come before the first declaration", allocator)
        case Diagnostic_NumberDigit:
            message = strings.concatenate({ "`", src[variant.pos:variant.pos + 1], "` isn't ", get_digit_description(variant.base) }, allocator)
        case Diagnostic_NumberSeparator:
            message = strings.clone("`_` must be between two digits", allocator)
        case Diagnostic_NumberNoDigits:
            before_length := i32(2) // The prefix, or a `p` and its sign

            switch src[variant.pos - 1] {
                case 'x', 'X', 'p', 'P':
                    before_length = 1
            }

            message = strings.concatenate({ "expected ", get_digit_description(variant.base), " after `", src[variant.pos - before_length:variant.pos], "`" }, allocator)
        case Diagnostic_NumberNoPower:
            message = strings.concatenate({ "`", src[variant.pos:token_list[variant.token_index + 1].start], "` needs `p` and a power" }, allocator)
        case Diagnostic_NumberNoBase:
            message = strings.concatenate({ "`", src[variant.pos:variant.pos + 1], "` needs `x` and a base before it" }, allocator)
        case Diagnostic_NumberPoint:
            message = strings.clone("a number has at most one point, before any scale", allocator)
        case Diagnostic_NumberScaleRepeated:
            message = strings.clone("a number has at most one scale", allocator)
        case Diagnostic_NumberBase:
            message = strings.clone("a scale's base must be at least 2", allocator)
        case Diagnostic_StringUnclosed:
            message = strings.clone("string has no closing `\"`", allocator)
        case Diagnostic_InterpolationUnclosed:
            message = strings.clone("`@(` has no closing `)`", allocator)
        case Diagnostic_StringEscape:
            text_end := token_list[variant.token_index + 1].start

            if variant.pos + 1 >= text_end { message = strings.clone("`\\` has nothing after it", allocator) }
            else {
                _, size := utf8.decode_rune_in_string(src[variant.pos + 1:text_end])

                message = strings.concatenate({ "`", src[variant.pos:variant.pos + 1 + i32(size)], "` isn't an escape" }, allocator)
            }
        case Diagnostic_StringUnicodeOpener:
            message = strings.clone("`\\u` needs `{` and hex digits", allocator)
        case Diagnostic_StringUnicodeCloser:
            message = strings.clone("expected a hex digit or `}`", allocator)
        case Diagnostic_StringUnicodeDigits:
            message = strings.clone("`\\u{…}` needs 1 to 6 hex digits", allocator)
        case Diagnostic_StringUnicodeValue:
            close := i32(strings.index_byte(src[variant.pos:], '}'))

            message = strings.concatenate({ "`", src[variant.pos:variant.pos + close + 1], "` isn't a Unicode scalar value" }, allocator)
        case Diagnostic_RawMisplaced:
            message = strings.clone("`@raw` must come directly before a string", allocator)
        case Diagnostic_RangeChained:
            message = strings.clone("a range can't be an end of another range", allocator)
        case Diagnostic_ArgumentMisplaced:
            message = strings.clone("a positional argument can't follow a named one", allocator)
        case Diagnostic_DelimiterUnclosed:
            opener := token_list[variant.token_index].kind
            closer := TokenKind._Delimiter_Closer_Paren

            #partial switch opener {
                case ._Delimiter_Opener_Brace:
                    closer = ._Delimiter_Closer_Brace
                case ._Delimiter_Opener_Bracket:
                    closer = ._Delimiter_Closer_Bracket
            }

            builder := strings.builder_make(allocator)

            write_token_kind_text(&builder, opener)
            strings.write_string(&builder, " has no closing ")
            write_token_kind_text(&builder, closer)

            message = strings.to_string(builder)
        case Diagnostic_DelimiterUnopened:
            closer := token_list[variant.token_index].kind
            opener := TokenKind._Delimiter_Opener_Paren

            #partial switch closer {
                case ._Delimiter_Closer_Brace:
                    opener = ._Delimiter_Opener_Brace
                case ._Delimiter_Closer_Bracket:
                    opener = ._Delimiter_Opener_Bracket
            }

            builder := strings.builder_make(allocator)

            write_token_kind_text(&builder, closer)
            strings.write_string(&builder, " has no opening ")
            write_token_kind_text(&builder, opener)

            message = strings.to_string(builder)
        case Diagnostic_NestingTooDeep:
            message = strings.clone("expression is nested too deeply", allocator)
    }

    return
}

// Returns how `category` reads in a message
@(private="file")
get_expected_category_description :: proc(category: ExpectedCategory) -> (description: string) {
    switch category {
        case ._Expression:
            description = "an expression"
        case ._Declaration:
            description = "a declaration"
        case ._ListItem:
            description = "a list item"
        case ._Name:
            description = "a name"
        case ._Type:
            description = "a type"
        case ._Parameter:
            description = "a parameter"
        case ._Argument:
            description = "an argument"
    }

    return
}

// Writes how `kind` reads in a message, as its spelling quoted (`@give`) or its description (a number)
@(private="file")
write_token_kind_text :: proc(builder: ^strings.Builder, kind: TokenKind) {
    switch text in TOKEN_KIND_TEXTS[kind] {
        case TokenKindText_Spelling:
            strings.write_string(builder, "`")
            strings.write_string(builder, text.spelling)
            strings.write_string(builder, "`")
        case TokenKindText_Description:
            strings.write_string(builder, text.description)
    }
}

// Returns how a digit of `base` reads in a message
@(private="file")
get_digit_description :: proc(base: DigitBase) -> (description: string) {
    switch base {
        case ._Binary:
            description = "a binary digit"
        case ._Octal:
            description = "an octal digit"
        case ._Decimal:
            description = "a decimal digit"
        case ._Hex:
            description = "a hex digit"
    }

    return
}
