# Marks the kitty window as "in Hermes" while hermes runs, so kitty.conf can forward
# Ctrl+Shift+C to the TUI (which owns mouse selection) instead of copying kitty's own (empty) selection.
function hermes --wraps hermes --description 'Hermes Agent (sets kitty user var in_hermes)'
    if set -q KITTY_WINDOW_ID
        printf '\e]1337;SetUserVar=in_hermes=MQ==\a'
    end
    command hermes $argv
    set -l rc $status
    if set -q KITTY_WINDOW_ID
        printf '\e]1337;SetUserVar=in_hermes\a'
    end
    return $rc
end
