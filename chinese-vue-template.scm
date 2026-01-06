; Vue模板中文检测查询 (tree-sitter-vue)

((text) @text
 (#match? @text "[\\u{4e00}-\\u{9fa5}]"))

((attribute_value) @attr
 (#match? @attr "[\\u{4e00}-\\u{9fa5}]"))

((interpolation (raw_text) @interp)
 (#match? @interp "[\\u{4e00}-\\u{9fa5}]"))
