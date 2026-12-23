package zen0__lexer

import "../shared"

// Returns the kind of the operator `text` (which must be one of the operators `lex_operator` consumes)
operator_kind :: proc(text: string) -> (kind: shared.TokenKind) {
    switch text {
        case "=":
            kind = ._Equals
        case "==":
            kind = ._Equals_Equals
        case "!=":
            kind = ._Bang_Equals
        case "<":
            kind = ._LessThan
        case "<=":
            kind = ._LessThan_Equals
        case ">":
            kind = ._GreaterThan
        case ">=":
            kind = ._GreaterThan_Equals
        case "!":
            kind = ._Bang
        case "+":
            kind = ._Plus
        case "+%":
            kind = ._Plus_Percent
        case "+|":
            kind = ._Plus_Pipe
        case "+=":
            kind = ._Plus_Equals
        case "+%=":
            kind = ._Plus_Percent_Equals
        case "+|=":
            kind = ._Plus_Pipe_Equals
        case "-":
            kind = ._Minus
        case "-%":
            kind = ._Minus_Percent
        case "-|":
            kind = ._Minus_Pipe
        case "-=":
            kind = ._Minus_Equals
        case "-%=":
            kind = ._Minus_Percent_Equals
        case "-|=":
            kind = ._Minus_Pipe_Equals
        case "*":
            kind = ._Star
        case "*%":
            kind = ._Star_Percent
        case "*|":
            kind = ._Star_Pipe
        case "*=":
            kind = ._Star_Equals
        case "*%=":
            kind = ._Star_Percent_Equals
        case "*|=":
            kind = ._Star_Pipe_Equals
        case "**":
            kind = ._Star_Star
        case "**%":
            kind = ._Star_Star_Percent
        case "**|":
            kind = ._Star_Star_Pipe
        case "**=":
            kind = ._Star_Star_Equals
        case "**%=":
            kind = ._Star_Star_Percent_Equals
        case "**|=":
            kind = ._Star_Star_Pipe_Equals
        case "/":
            kind = ._Slash
        case "/%":
            kind = ._Slash_Percent
        case "/|":
            kind = ._Slash_Pipe
        case "/=":
            kind = ._Slash_Equals
        case "/%=":
            kind = ._Slash_Percent_Equals
        case "/|=":
            kind = ._Slash_Pipe_Equals
        case "//":
            kind = ._Slash_Slash
        case "//%":
            kind = ._Slash_Slash_Percent
        case "//|":
            kind = ._Slash_Slash_Pipe
        case "//=":
            kind = ._Slash_Slash_Equals
        case "//%=":
            kind = ._Slash_Slash_Percent_Equals
        case "//|=":
            kind = ._Slash_Slash_Pipe_Equals
        case "%":
            kind = ._Percent
        case "%=":
            kind = ._Percent_Equals
        case "%%":
            kind = ._Percent_Percent
        case "%%=":
            kind = ._Percent_Percent_Equals
    }

    return
}
