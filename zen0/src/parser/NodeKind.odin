package zen0__parser

NodeKind :: enum u8 {
    _Error,          // Anything malformed
    _File,           // The whole file
    _Declaration,    // `name : [Type] : value` or `name : [Type] = value`
    _Name,           // A single identifier, or `@`
    _MemberAccess,   // `a.b`
    _Construction,   // `T val`
    _BraceLiteral,   // `{ item, item, }`
    _BraceItem,      // One item of a brace literal (its meaning is decided later, by the type it constructs)
    _TypeAnnotation, // The type slot of a declaration (`: Type :`)
}
