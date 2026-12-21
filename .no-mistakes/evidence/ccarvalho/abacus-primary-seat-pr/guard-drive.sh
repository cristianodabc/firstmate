#!/usr/bin/env bash
W=$1; E=$2
P=$(mktemp -d "${TMPDIR:-/tmp}/fm-pw.XXXXXX"); A=$(mktemp -d "${TMPDIR:-/tmp}/fm-alias.XXXXXX")
G() { command git -C "$P" -c user.name=t -c user.email=t@example.invalid "$@"; }
command git init -q "$P"; G commit -q --allow-empty -m i; : > "$P/AGENTS.md"
mkdir -p "$P/bin" "$P/projects/demo/subdir" "$P/data"
cp "$W/bin/fm-project-write-pretool-check.sh" "$W/bin/fm-primary-scope-lib.sh" "$P/bin/"
echo x > "$P/projects/demo/README.md"; echo y > "$P/data/real.md"
ln -s "$P/projects/demo/subdir" "$A/alias"
ln -s "$A/alias/../README.md" "$P/data/note.md"
ln -s ../projects/demo/README.md "$P/data/rel.md"
ln -s "$A/alias/../NEW.md" "$P/data/dangling.md"
run(){ printf '%-52s' "$1"; printf '{"tool_name":"Write","cwd":"%s","tool_input":{"file_path":"%s"}}' "$P" "$2" | env -u FM_TASK_ID -u FM_HOME -u FM_ALLOW_PROJECT_WRITE bash "$P/bin/fm-project-write-pretool-check.sh" >/dev/null 2>"$A/err"; c=$?; echo "exit=$c $(jq -r '.hookSpecificOutput.permissionDecision // empty' <"$A/err" 2>/dev/null)"; }
run "reported: file link -> alias/../README.md" "$P/data/note.md"
run "file symlink -> ../projects/demo/README.md" "$P/data/rel.md"
run "dangling link via alias/.. (new file)" "$P/data/dangling.md"
run "control: plain data/real.md (expect allow)" "$P/data/real.md"
run "control: write outside home (expect allow)" "$A/other.md"
rm -rf "$P" "$A"
