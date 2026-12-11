#!/usr/bin/env zsh
source "${PROMPT_BUILDER:?set PROMPT_BUILDER to a zpm-zsh/prompt-builder checkout}/ci/harness.zsh"

load_plugin colors

local root="$(mktemp -d)"
trap 'command rm -rf "$root"' EXIT
mkdir -p "$root/app/sub" "$root/none" "$root/nover"
print -r -- '{"name":"app","author":{"name":"bob","version":"9"},"version":"1.4.0"}' >| "$root/app/package.json"
print -r -- '{"name":"x"}' >| "$root/nover/package.json"

cd "$root/app"
load_plugin pr-package

run_hooks
assert_match '^ ?[^ ]+ app@1\.4\.0$' "$(plain "$pr_package")" 'name@version shown, nested keys ignored'

cd "$root/app/sub"
run_hooks
assert_match 'app@1\.4\.0' "$(plain "$pr_package")" 'found from a subdirectory'

cd "$root/app"
sleep 1
print -r -- '{"name":"app","version":"2.0.0"}' >| "$root/app/package.json"
run_hooks
assert_match 'app@2\.0\.0' "$(plain "$pr_package")" 'cache refreshed when mtime changes'

cd "$root/nover"
run_hooks
assert_eq '' "$pr_package" 'hidden without version'

cd "$root/none"
run_hooks
assert_eq '' "$pr_package" 'hidden without package.json'

cd "$root/app"
PR_PACKAGE_SYMBOL='%'
run_hooks
assert_eq 0 "$(plain "$pr_package" | grep -c '%{')" 'a literal % does not open a prompt escape'
PR_PACKAGE_SYMBOL=X
run_hooks
assert_match 'X app@2' "$(plain "$pr_package")" 'PR_PACKAGE_SYMBOL set after load takes effect'

print -r -- '{"name":"100%d","version":"1.0.0"}' >| "$root/app/package.json"
touch -d '+5 seconds' "$root/app/package.json"
run_hooks
assert_match '100%d@1\.0\.0' "$(plain "$pr_package")" '% in the package name is shown literally'

harness_finish
