package zen0__shared

// The kind of a node
NodeKind :: enum u8 {
    _Error,                       // Anything malformed
    _File,                        // The whole file
    _Declaration,                 // `[@mut] name : [Type] : value` or `[@mut] name : [Type] = value`
    _Name_Declared,               // The name a declaration declares, or one a `@for` declares (before its `@in`)
    _Name_Referenced,             // A use of a name (an identifier or `@`, including the name after a `.`)
    _Label_Declared,              // The label a block, an `@if` chain or a loop declares (`$_name` before it, its first child)
    _Label_Referenced,            // A use of a label (`$_name` after `@give`, `@break` or `@continue`, naming what it leaves)
    _Unsettled_Blank,             // A bare `_` that is neither a whole assignment target nor a whole type
    _Discard,                     // A bare `_` as the whole target of an assignment (`_ = value`), or as a name of a `@for` (`@for _ @in xs`)
    _Infer,                       // A bare `_` as the whole type of a declaration (`name : _ = value`), the whole result of a signature (`-> _`), or a whole argument of a type application (`Array[I32, _]`)
    _MemberAccess,                // `a.b`
    _Construction,                // `T val`
    _TypeApplication,             // `T[argument, argument, ]`, where `T` is a type (itself a type)
    _Operation_Binary_Arithmetic, // `a + b` (any arithmetic operator with two operands)
    _Operation_Prefix_Arithmetic, // `-a` (any arithmetic prefix operator)
    _Range,                       // `a..<b`, `a..=b`, `a..`, `..<b`, `..=b` or `..` (its children are the ends given, a lone one being the start when it comes before the operator)
    _Operation_Binary_Comparison, // `a < b`, `a < b <= c` (any comparison operators, one node for the whole chain)
    _Operation_Binary_Logic,      // `a @and b` or `a @or b`
    _Operation_Prefix_Logic,      // `!a`
    _Unsettled_Operators,         // An expression whose grouping is unsettled, its operators and operands left ungrouped (something that may be a type or a value is followed by `-`, `-%` or `-|`)
    _Literal_Number,              // `123`, `0h1.8x2p3` (any `_Number` token)
    _Literal_String,              // `"text"`, or a run of `|"` lines (with any `@raw` before an opener)
    _Interpolation,               // `@(expression)` in a string
    _Literal_Brace,               // `{ list item, list item, }`
    _Unsettled_BraceListItem,     // One list item of a brace literal (unsettled until the type it constructs is known)
    _Signature,                   // `(name : Type, ...) -> Type` (its parameters, each a `_Declaration`, then any `_Result`), on its own or the start of a procedure literal
    _Literal_Procedure,           // `(name : Type, ...) -> Type @do { ... }` (its `_Signature`, then its `_Body`)
    _Result,                      // The result slot of a signature (the type after `->`)
    _Group,                       // `(expression)` (it takes the shape of the expression inside it)
    _Call,                        // `f(argument, argument, )`, where `f` is a value
    _Argument,                    // One argument of a call or a type application (`value` or `name = value`)
    _Unsettled_Postfix,           // A `(` or `[` after something that may be a type or a value, with every postfix step after it (grouped once the checker knows which)
    _Unsettled_Parens,            // One `( list item, list item, )` step of an `_Unsettled_Postfix`
    _Unsettled_ParenListItem,     // One list item of an `_Unsettled_Parens` (`value` or `name = value`)
    _Unsettled_Brackets,          // One `[ list item, list item, ]` step of an `_Unsettled_Postfix`
    _Unsettled_BracketListItem,   // One list item of an `_Unsettled_Brackets` (`value` or `name = value`)
    _TypeAnnotation,              // The type slot of a declaration (`: Type :`)
    _Block,                       // `@block { line\n line }`, or with a label before the `@block` (a block standing on its own)
    _Body,                        // `@do { line\n line }` (the body of an arm of an `@if` chain or of a loop)
    _Assignment,                  // `target = value` (a whole line)
    _Assignment_Compound,         // `target += value` (any compound operator, a whole line)
    _Give,                        // `@give value` or `@give $_name value` (a whole line, leaving the nearest block whose value is used, or the labelled one, with `value`)
    _Break,                       // `@break` or `@break $_name` (a whole line, leaving the innermost loop, or the labelled one)
    _Continue,                    // `@continue` or `@continue $_name` (a whole line, starting the next pass of the innermost loop, or the labelled one)
    _Return,                      // `@return value` or `@return` (a whole line, leaving the procedure with `value`, or with nothing when it has no result)
    _If,                          // `@if c @do { ... } @elif c @do { ... } @else @do { ... }`, or with a label before the `@if`
    _IfBranch,                    // One arm of an `@if` chain, of a `@while` and its tail, or of a `@for`'s tail (its keyword says whether a condition comes before the body)
    _ForBranch,                   // The repeating arm of a `@for` (`[@mut] name, ... @in source, ... @do { ... }`: its names, then its sources, then its body)
    _Loop_Bare,                   // `@loop @do { ... }`, or with a label before the `@loop` (no condition or sources; its body repeats until something leaves it)
    _Loop_While,                  // `@while c @do { ... }`, then any `@elif` and `@else` arms, or with a label before the `@while` (its first arm repeats while `c` holds; when `c` fails, the rest are tried as an `@if` chain's are)
    _Loop_For,                    // `@for x @in xs @do { ... }`, then any `@elif` and `@else` arms, or with a label before the `@for` (its first arm repeats once for each step of its sources, taken side by side; when they run out, the rest are tried as an `@if` chain's are)
}
