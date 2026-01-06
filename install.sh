#!/bin/bash

CHECKER_DIR="$HOME/chinese-checker"
PARSER_DIR="$CHECKER_DIR/parsers"
CONFIG_FILE="$CHECKER_DIR/config.json"

echo "Installing chinese-checker..."

mkdir -p "$PARSER_DIR"

# install parsers
parsers=(
    "tree-sitter-vue:https://github.com/tree-sitter-grammars/tree-sitter-vue.git"
    "tree-sitter-typescript:https://github.com/tree-sitter/tree-sitter-typescript.git"
    "tree-sitter-javascript:https://github.com/tree-sitter/tree-sitter-javascript.git"
)

for parser_info in "${parsers[@]}"; do
    name="${parser_info%%:*}"
    url="${parser_info#*:}"
    parser_path="$PARSER_DIR/$name"

    if [ ! -d "$parser_path" ]; then
        echo "Installing $name..."
        git clone "$url" "$parser_path" 2>/dev/null
        if [ $? -ne 0 ]; then
            echo "Failed to install $name" >&2
            exit 1
        fi
    else
        echo "$name already installed."
    fi
done

# vue parser tree-sitter.json
vue_parser_path="$PARSER_DIR/tree-sitter-vue"
cat > "$vue_parser_path/tree-sitter.json" << 'EOF'
{
  "metadata": {
    "version": "0.3.0",
    "description": "Vue grammar for tree-sitter"
  },
  "grammars": [
    {
      "name": "vue",
      "scope": "source.vue",
      "file-types": ["vue"],
      "path": "."
    }
  ]
}
EOF

# 创建 config.json
cat > "$CONFIG_FILE" << EOF
{
  "parser-directories": [
    "$PARSER_DIR"
  ]
}
EOF

chmod +x "$CHECKER_DIR/chinese-checker.sh"

rm -f "$HOME/.local/bin/ckc"
ln -s "$CHECKER_DIR/chinese-checker.sh" "$HOME/.local/bin/ckc"
echo "Created symlink: ~/.local/bin/ckc -> $CHECKER_DIR/chinese-checker.sh"

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo ""
    echo "Note: Add ~/.local/bin to your PATH by adding this to your ~/.zshrc or .bashrc..."
    echo '  export PATH="$HOME/.local/bin:$PATH"'
fi

echo ""
echo "Installation complete!"
echo "Usage: ckc <files>"
