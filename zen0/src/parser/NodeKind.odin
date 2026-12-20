package zen0__parser

NodeKind :: enum u8 {
    _Error,          // Anything malformed
    _File,           // The whole file
    _Declaration,    // `[@mut] name : [Type] : value` or `[@mut] name : [Type] = value`
    _Name,           // A single identifier, `@` or `_`
    _MemberAccess,   // `a.b`
    _Construction,   // `T val`
    _BraceLiteral,   // `{ item, item, }`
    _BraceItem,      // One item of a brace literal (its meaning is decided later, by the type it constructs)
    _TypeAnnotation, // The type slot of a declaration (`: Type :`)
    _Block,          // `@do { line\n line }`
    _Assignment,     // `target = value` (a whole line)
    _If,             // `@if c @do { ... } @elif c @do { ... } @else @do { ... }`
    _Branch,         // One arm of an `@if` (its keyword says whether a condition comes before the block)
}
