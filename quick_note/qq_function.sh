qq() {
    # Ensure consistent behavior in zsh by emulating ksh, which is similar to bash.
    [ -n "$ZSH_VERSION" ] && emulate -L ksh

    local msg=""
    local append_only=false
    local message_only=false
    local OPTIND
    local last_command

    # Reset OPTIND to ensure getopts works correctly in different shell sessions.
    OPTIND=1

    # Use getopts for POSIX-compliant flag parsing.
    # Handles combined flags like -am as well as -a -m.
    while getopts "am:" opt; do
        case "$opt" in
            a)
                append_only=true
                ;;
            m)
                msg="$OPTARG"
                message_only=true
                ;;
            \?)
                echo "Invalid option: -$OPTARG" >&2
                echo "Usage: qq [-a] [-m <msg>]"
                return 1
                ;;
            :)
                echo "Option -$OPTARG requires an argument." >&2
                return 1
                ;;
        esac
    done

    shift $((OPTIND - 1))

    local output_file="$HOME/raw_dump.md"
    local timestamp
    timestamp=$(date +"%Y-%m-%d %H:%M")
    local header="## [$timestamp]"
    local content=""

    # Only retrieve the last command if we are not in a mode that ignores it.
    if [ "$append_only" = false ]; then
        if [ -n "$ZSH_VERSION" ]; then
            # In zsh, the function call is not in the history yet, so the last command is -1.
            last_command=$(fc -ln -1 -1)
        else
            # In bash, the function call is in the history, so we need the one before it (-2).
            last_command=$(fc -ln -2 -2)
        fi
    fi

    # --- Flag Logic ---

    # 1. qq -am "<msg>": Append only the provided message.
    if [ "$append_only" = true ] && [ "$message_only" = true ]; then
        content="$msg"
    # 2. qq -a: Open editor and save only the message.
    elif [ "$append_only" = true ]; then
        local temp_file
        temp_file=$(mktemp)
        # Use ${EDITOR:-vim} to provide 'vim' as a default if $EDITOR is not set.
        if ! ${EDITOR:-vim} "$temp_file"; then
            echo "Editor closed without saving. Aborting."
            rm "$temp_file"
            return 1
        fi
        content=$(cat "$temp_file")
        rm "$temp_file"
    # 3. qq -m "<msg>": Capture last command and append with the provided message.
    elif [ "$message_only" = true ]; then
        content="Last command:\n\`\`\`bash
$last_command
\`\`\`\n\n$msg"
    # 4. qq: Capture last command, open editor for a message, and save both.
    else
        local temp_file
        temp_file=$(mktemp)
        if ! ${EDITOR:-vim} "$temp_file"; then
            echo "Editor closed without saving. Aborting."
            rm "$temp_file"
            return 1
        fi
        local user_message
        user_message=$(cat "$temp_file")
        rm "$temp_file"
        
        # Only create an entry if the user actually wrote a message.
        if [ -n "$user_message" ]; then
             content="Last command:\n\`\`\`bash
$last_command
\`\`\`\n\n$user_message"
        fi
    fi

    # Append the final content to the output file if it's not empty.
    if [ -n "$content" ]; then
        # Use printf for better portability than 'echo -e'.
        printf "%s\n%s\n\n" "$header" "$content" >> "$output_file"
        echo "Note appended to $output_file"
    else
        echo "No message provided. Nothing appended."
    fi
}
