#!/bin/bash
# Check that each article that continues from a previous one begins with the same code.

articles_with_own_code=(
    "004-lost-in-space"
)

cd "$(dirname "$0")" || exit 1

# Only use color when the output goes to a terminal.
if [ -t 1 ]; then
    red=$'\e[31m'
    green=$'\e[32m'
    reset=$'\e[0m'
fi

print_differences() {
    diff -r -N -U0 -x .zig-cache -x zig-out -x zig-pkg -x .DS_Store "$1" "$2" |
        awk -v red="$red" -v green="$green" -v reset="$reset" '
            /^diff / { header = 2; next }
            header == 2 { header = 1; next }
            header == 1 { header = 0; file = $0; sub(/^[+][+][+] /, "", file); sub(/\t.*/, "", file); next }
            /^@@/ { line = $3; sub(/^[+]/, "", line); sub(/,.*/, "", line); print "\n  " file ":" line; next }
            /^-/ { print "    " red "- " substr($0, 2) reset; next }
            /^[+]/ { print "    " green "+ " substr($0, 2) reset; next }
            { print "    " $0 }
        '
}

previous=""
failed=0

for article in [0-9][0-9][0-9]-*; do
    case " ${articles_with_own_code[*]} " in
        *" $article "*) continues=0 ;;
        *) continues=1 ;;
    esac

    if [ -n "$previous" ] && [ "$continues" -eq 1 ]; then
        differences="$(print_differences "$previous/end" "$article/begin")"

        if [ -n "$differences" ]; then
            failed=1
            echo "${red}- $previous/end${reset}"
            echo "${green}+ $article/begin${reset}"
            echo "$differences"
            echo
        fi
    fi

    previous="$article"
done

exit "$failed"
