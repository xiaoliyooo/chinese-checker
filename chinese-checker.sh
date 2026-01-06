#!/bin/bash

# 检测 vue/js/ts 文件中的未做国际化的中文
# 排除 console 和 注释

CHECKER_DIR="$HOME/chinese-checker"
PARSER_DIR="$CHECKER_DIR/parsers"
CONFIG_FILE="$CHECKER_DIR/config.json"
QUERY_FILE_VUE="$CHECKER_DIR/chinese-vue-template.scm"
QUERY_FILE_CODE="$CHECKER_DIR/chinese-ts-code.scm"

# 检查是否已安装
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Error: chinese-checker is not installed. Please run install.sh first." >&2
    exit 1
fi

if [ "$#" -eq 0 ]; then
    echo "Usage: ckc <files>"
    exit 1
fi

# 过滤注释
filter_comments() {
    grep -v '//' | grep -v '/\*' | grep -v '\*/' | grep -v '<!--' | grep -v '^ *\*'
}

# 提取行号
extract_line() {
    echo "$1" | sed -n 's/.*start: (\([0-9]*\),.*/\1/p'
}

# 提取文本内容
extract_text() {
    echo "$1" | sed -n 's/.*text: `\(.*\)`$/\1/p'
}

format_output() {
    local file="$1"
    local abs_path=$(cd "$(dirname "$file")" && pwd)/$(basename "$file")

    while IFS= read -r line; do
        [ -z "$line" ] && continue
        local ln=$(extract_line "$line")
        local text=$(extract_text "$line")
        # tree-sitter index 从0开始
        local display_ln=$((ln + 1))
        echo "$abs_path:::$display_ln:::$text"
    done
}

# 提取Vue文件中的script内容
extract_script() {
    local file="$1"
    local temp_script="$2"
    awk '
        /<script[^>]*>/ {
            in_script=1;
            if (match($0, /<script[^>]*>/)) {
                content = substr($0, RSTART + RLENGTH)
                if (content != "" && content !~ /^[[:space:]]*$/) {
                    print content
                }
            }
            next
        }
        /<\/script>/ { in_script=0; next }
        in_script { print }
    ' "$file" > "$temp_script"

    awk '/<script[^>]*>/ { print NR; exit }' "$file"
}

# 处理TS代码
process_code() {
    local temp_file="$1"
    local original_file="$2"
    local line_offset="$3"
    local temp_output="/tmp/ts_output_$$"

    tree-sitter query --config-path "$CONFIG_FILE" --scope source.ts --captures "$QUERY_FILE_CODE" "$temp_file" 2>/dev/null > "$temp_output"

    local exclude_lines=""
    while IFS= read -r line; do
        if echo "$line" | grep -q -- '- exclude'; then
            local ln=$(extract_line "$line")
            [ -n "$ln" ] && exclude_lines="$exclude_lines $ln"
        fi
    done < "$temp_output"

    while IFS= read -r line; do
        [ -z "$line" ] && continue
        if echo "$line" | grep -q -- '- match'; then
            if echo "$line" | grep -qE '[一-龥]'; then
                local match_ln=$(extract_line "$line")
                local skip=0
                for el in $exclude_lines; do
                    if [ "$match_ln" = "$el" ]; then
                        skip=1
                        break
                    fi
                done
                if [ "$skip" = "0" ]; then
                    if [ -n "$line_offset" ] && [ "$line_offset" -gt 0 ]; then
                        local adjusted_ln=$((match_ln + line_offset))
                        echo "$line" | sed "s/start: ($match_ln,/start: ($adjusted_ln,/"
                    else
                        echo "$line"
                    fi
                fi
            fi
        fi
    done < "$temp_output"

    rm -f "$temp_output"
}

for file in "$@"; do
    if [[ "$file" == *.vue ]]; then
        # Vue模板
        tree-sitter query --config-path "$CONFIG_FILE" --scope source.vue --captures "$QUERY_FILE_VUE" "$file" 2>/dev/null | grep -E '[一-龥]' | filter_comments | format_output "$file"

        # Vue脚本
        temp_script="/tmp/vue_script_$$.ts"
        script_start=$(extract_script "$file" "$temp_script")

        if [ -s "$temp_script" ]; then
            process_code "$temp_script" "$file" "$script_start" | filter_comments | format_output "$file"
        fi
        rm -f "$temp_script"

    elif [[ "$file" == *.js ]] || [[ "$file" == *.ts ]] || [[ "$file" == *.tsx ]] || [[ "$file" == *.jsx ]]; then
        process_code "$file" "" "0" | filter_comments | format_output "$file"
    fi
done
