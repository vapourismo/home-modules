argparse 'r=' -- $argv
or exit

set name "$argv"
if ! string match -qr '\S' -- "$name"
    echo "Workspace name is required." >&2
    exit 1
end

set rev "@-"
if set -q _flag_r
    set rev $_flag_r
end

if ! jj log -r $rev 2>/dev/null >/dev/null
    echo "Revision $rev does not exist."
    exit 1
end

jj wrun -r $rev -n $name -- $SHELL
