function opencode --description "Run opencode with MCP secrets sourced from 1Password"
    # Clients connect to the shared server (systemd opencode.service), which
    # spawns the MCP processes itself, so these tokens only matter for a private
    # --standalone server. Skip the op reads otherwise so launching doesn't
    # trigger a 1Password unlock.
    if not contains -- --standalone $argv
        command opencode $argv
        return
    end

    # Cache secrets in global vars per shell so we only pay the op-read latency
    # once per fish session. The local MCP servers read these via {env:...}
    # interpolation in opencode.json.
    if not set --query __opencode_github_pat
        if command --query op
            set --local pat (op read --account $OP_ACCOUNT --no-newline "op://Employee/OpenCode GitHub MCP/credential" 2>/dev/null)
            if test -n "$pat"
                set --global __opencode_github_pat $pat
            end
        end
    end

    if not set --query __opencode_slack_xoxp
        if command --query op
            set --local token (op read --account $OP_ACCOUNT --no-newline "op://Employee/OpenCode Slack MCP/credential" 2>/dev/null)
            if test -n "$token"
                set --global __opencode_slack_xoxp $token
            end
        end
    end

    GITHUB_PERSONAL_ACCESS_TOKEN=$__opencode_github_pat SLACK_MCP_XOXP_TOKEN=$__opencode_slack_xoxp command opencode $argv
end
