package zen0__tests__parser

import "../../src/parser"

ExpectedNode :: struct {
    depth: int,
    kind: parser.NodeKind,
    text: string,
}
