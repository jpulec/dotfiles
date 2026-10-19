# Completions for the skydive CLI, which ships none of its own.
# Agent and workspace lookups hit the network, so results are cached in global
# variables once per fish session -- same pattern as functions/opencode.fish.

function __skydive_agents_json
    if not set --query __skydive_agents_json_cache
        set --local json (command skydive agents list --json 2>/dev/null | string collect)
        if test -n "$json"
            set --global __skydive_agents_json_cache $json
        end
    end
    if set --query __skydive_agents_json_cache
        printf '%s' $__skydive_agents_json_cache
    end
end

function __skydive_agent_names
    __skydive_agents_json | jq --raw-output '.[].name' 2>/dev/null | sort --unique
end

function __skydive_agent_ids
    __skydive_agents_json | jq --raw-output '.[] | "\(.id)\t\(.name)"' 2>/dev/null
end

function __skydive_workspace_slugs
    if not set --query __skydive_workspace_slugs_cache
        set --local slugs (command skydive workspace list --json 2>/dev/null | jq --raw-output '.[] | "\(.slug)\t\(.name)"' 2>/dev/null)
        if test -n "$slugs"
            set --global __skydive_workspace_slugs_cache $slugs
        end
    end
    if set --query __skydive_workspace_slugs_cache
        printf '%s\n' $__skydive_workspace_slugs_cache
    end
end

complete --command skydive --no-files

# Global options
complete --command skydive --long-option json --description "Output as JSON"
complete --command skydive --long-option quiet --description "Print only primary value"
complete --command skydive --long-option api-url --exclusive --description "Override API base URL"
complete --command skydive --short-option v --long-option version --description "Show version number"
complete --command skydive --short-option h --long-option help --description "Show help"

# Top-level commands
complete --command skydive --condition __fish_use_subcommand --arguments auth --description "Manage authentication"
complete --command skydive --condition __fish_use_subcommand --arguments chat --description "Open the chat TUI, or -p for a one-shot"
complete --command skydive --condition __fish_use_subcommand --arguments agents --description "Manage agents"
complete --command skydive --condition __fish_use_subcommand --arguments keys --description "Manage API keys for an agent"
complete --command skydive --condition __fish_use_subcommand --arguments secrets --description "Manage an agent's secrets"
complete --command skydive --condition __fish_use_subcommand --arguments workspace --description "List or switch workspaces"

# auth
complete --command skydive --condition "__fish_seen_subcommand_from auth; and not __fish_seen_subcommand_from login logout status" --arguments login --description "Authenticate with a Skydive API key (or --web for chat)"
complete --command skydive --condition "__fish_seen_subcommand_from auth; and not __fish_seen_subcommand_from login logout status" --arguments logout --description "Clear stored credentials"
complete --command skydive --condition "__fish_seen_subcommand_from auth; and not __fish_seen_subcommand_from login logout status" --arguments status --description "Show current authentication state"
complete --command skydive --condition "__fish_seen_subcommand_from auth; and __fish_seen_subcommand_from login" --long-option web --description "Authenticate for chat via the browser"

# chat
complete --command skydive --condition "__fish_seen_subcommand_from chat" --short-option p --long-option print --description "Non-interactive: send one prompt, print the reply, exit"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option agent --exclusive --arguments "(__skydive_agent_names)" --description "Target agent by id, slug, or name"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option conversation --long-option resume --exclusive --description "Continue an existing conversation by id"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option new --description "Start a fresh conversation instead of the conversation list"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option share-machine --description "Share this machine with the agent over the portal"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option no-share-machine --description "Disable machine sharing for this invocation"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option theme --exclusive --arguments "tokyonight tokyonight-day catppuccin-mocha catppuccin-latte gruvbox-dark gruvbox-light solarized-dark solarized-light nord dracula one-dark one-light rose-pine rose-pine-dawn everforest-dark everforest-light github-dark github-light kanagawa cursor-dark" --description "Pin a colorscheme"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option notify --description "Notify when a run finishes or needs input"
complete --command skydive --condition "__fish_seen_subcommand_from chat" --long-option no-notify --description "Disable desktop notifications"

# agents
complete --command skydive --condition "__fish_seen_subcommand_from agents; and not __fish_seen_subcommand_from list get create" --arguments list --description "List agents"
complete --command skydive --condition "__fish_seen_subcommand_from agents; and not __fish_seen_subcommand_from list get create" --arguments get --description "Get agent details"
complete --command skydive --condition "__fish_seen_subcommand_from agents; and not __fish_seen_subcommand_from list get create" --arguments create --description "Create a new agent"
complete --command skydive --condition "__fish_seen_subcommand_from agents; and __fish_seen_subcommand_from get" --arguments "(__skydive_agent_ids)"

# keys
complete --command skydive --condition "__fish_seen_subcommand_from keys; and not __fish_seen_subcommand_from list create revoke" --arguments list --description "List API keys for an agent"
complete --command skydive --condition "__fish_seen_subcommand_from keys; and not __fish_seen_subcommand_from list create revoke" --arguments create --description "Create a new API key for an agent"
complete --command skydive --condition "__fish_seen_subcommand_from keys; and not __fish_seen_subcommand_from list create revoke" --arguments revoke --description "Revoke an API key"

# secrets
complete --command skydive --condition "__fish_seen_subcommand_from secrets; and not __fish_seen_subcommand_from list set rm delete" --arguments list --description "List secret names for an agent"
complete --command skydive --condition "__fish_seen_subcommand_from secrets; and not __fish_seen_subcommand_from list set rm delete" --arguments set --description "Set (create or overwrite) a secret"
complete --command skydive --condition "__fish_seen_subcommand_from secrets; and not __fish_seen_subcommand_from list set rm delete" --arguments rm --description "Remove a secret from the agent"

# keys and secrets both require --agent-id; complete ids labeled by agent name
complete --command skydive --condition "__fish_seen_subcommand_from keys secrets" --long-option agent-id --exclusive --arguments "(__skydive_agent_ids)" --description "Agent ID"

# workspace
complete --command skydive --condition "__fish_seen_subcommand_from workspace; and not __fish_seen_subcommand_from list switch" --arguments list --description "List workspaces on your account"
complete --command skydive --condition "__fish_seen_subcommand_from workspace; and not __fish_seen_subcommand_from list switch" --arguments switch --description "Switch which workspace skydive chat uses"
complete --command skydive --condition "__fish_seen_subcommand_from workspace; and __fish_seen_subcommand_from switch" --arguments "(__skydive_workspace_slugs)"
