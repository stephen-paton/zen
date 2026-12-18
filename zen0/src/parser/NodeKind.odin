package zen0__parser

NodeKind :: enum u8 {
    _Error,        // anything malformed
    _File,         // the whole file
    _Declaration,  // `name : [Type] : value` or `name : [Type] = value`
    _MemberAccess, // `a.b`
    _Construction, // `T val`
    _BraceLiteral, // `{ item, item, }`
}
