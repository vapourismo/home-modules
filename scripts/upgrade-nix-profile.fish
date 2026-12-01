function log_entry
    printf '%s %s\n' (date -u '+%Y-%m-%dT%H:%M:%SZ') "$argv"
end

function profile_query
    set -l profile (nix profile list --json 2>/dev/null)
    and printf '%s\n' $profile | jq $argv 2>/dev/null
end

function log_finish --on-event fish_exit
    log_entry 'finished Nix profile upgrade job'
end

log_entry 'starting Nix profile upgrade job'

set -l packages (profile_query -r '.elements | keys[]')
or begin
    log_entry 'failed to list profile packages'
    exit 1
end

set -l result 0
for package in $packages
    set -l before (profile_query -cer --arg name "$package" '
        .elements[$name] | select(. != null) |
        if .originalUrl then .storePaths else "store-only" end
    ')
    or begin
        log_entry "failed to inspect $package"
        set result 1
        continue
    end
    if test "$before" = store-only
        log_entry "skipped $package (no upgrade source)"
        continue
    end

    if not nix profile upgrade --impure -- "$package" &>/dev/null
        log_entry "failed to upgrade $package"
        set result 1
        continue
    end

    set -l after (profile_query -ce --arg name "$package" '.elements[$name].storePaths')
    if test $status -ne 0
        log_entry "failed to verify upgrade of $package"
        set result 1
    else if test "$before" = "$after"
        log_entry "unchanged $package"
    else
        log_entry "upgraded $package"
    end
end

exit $result
