#!/bin/bash

# Claude Code PostToolUse Hook for Atuin Integration
# Captures bash commands executed by Claude Code and adds them to Atuin history

# Read hook data from stdin
read -r hook_data

# Extract values from JSON
tool_name=$(echo "$hook_data" | jq -r '.tool_name // empty')
command=$(echo "$hook_data" | jq -r '.tool_input.command // empty')
cwd=$(echo "$hook_data" | jq -r '.cwd // empty')

# Only process Bash tool executions
if [[ "$tool_name" != "Bash" ]] || [[ -z "$command" ]]; then
  exit 0
fi

# Add command to Atuin history with proper directory context
if command -v atuin &> /dev/null && [ -n "$command" ]; then
  # Use subshell to avoid affecting parent shell state
  (
    # Change to the directory where the command was executed
    cd "$cwd" 2>/dev/null || exit 0

    # Start and end history entry using atuin's proper API
    id=$(atuin history start -- "$command" 2>/dev/null)
    if [ -n "$id" ]; then
      atuin history end --exit 0 "$id" 2>/dev/null
    fi
  )
fi

exit 0
