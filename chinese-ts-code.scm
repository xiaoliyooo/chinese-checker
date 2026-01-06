; Ts/Js文件中文检测 (tree-sitter-typescript)

; 普通字符串
((string) @match
  (#match? @match "[\\p{Han}]"))

; 模板字符串
((template_string) @match
  (#match? @match "[\\p{Han}]"))

; console.xxx('中文')
(call_expression
  function: (member_expression
    object: (identifier) @_obj)
  arguments: (arguments (string) @exclude)
  (#eq? @_obj "console")
  (#match? @exclude "[\\p{Han}]"))

; 模板字符串console节点 console.xxx(`中文`)
(call_expression
  function: (member_expression
    object: (identifier) @_obj2)
  arguments: (arguments (template_string) @exclude)
  (#eq? @_obj2 "console")
  (#match? @exclude "[\\p{Han}]"))

; 注释
((comment) @exclude
  (#match? @exclude "[\\p{Han}]"))
