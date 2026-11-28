{ inputs, ... }:
{
  darwinSystemModules = [
    (
      { lib, pkgs, ... }:
      let
        system = pkgs.stdenv.hostPlatform.system;
        opencode2 = inputs.llm-agents.packages.${system}.opencode2;

        # opencode2 prints its own completion script; build it from the same
        # package that is installed so the completions follow the binary's
        # version instead of being copied into this file by hand.
        opencodeCompletions = pkgs.runCommand "opencode2-zsh-completions" { } ''
          mkdir -p $out/share/zsh/site-functions
          export HOME=$TMPDIR/home
          export XDG_CONFIG_HOME=$TMPDIR/config
          export XDG_DATA_HOME=$TMPDIR/data
          export XDG_CACHE_HOME=$TMPDIR/cache
          mkdir -p "$HOME" "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
          ${lib.getExe opencode2} --completions zsh \
            > $out/share/zsh/site-functions/_opencode
        '';
      in
      {
        environment.systemPackages = [ opencodeCompletions ];

        programs.zsh = {
          enable = true;
          enableCompletion = true;

          # compinit is run below, after the opencode completions are added.
          enableGlobalCompInit = false;

          enableAutosuggestions = true;
          enableSyntaxHighlighting = true;

          histSize = 100000;
          histFile = "$HOME/.zsh_history";

          # The prompt is defined in interactiveShellInit.
          promptInit = "";

          interactiveShellInit = ''
            setopt HIST_IGNORE_DUPS
            setopt SHARE_HISTORY
            setopt EXTENDED_HISTORY

            # Disable ^S and ^Q flow control.
            unsetopt FLOW_CONTROL

            alias rm='rm -iv'
            alias ls='eza -lg'
            alias tree='eza -lgT'

            alias gs='git status'
            alias gd='git diff'
            alias gdc='git diff --cached'
            alias gca='git commit --amend'
            alias gcv='git commit --verbose'
            alias gap='git add -p'
            alias gl='git log --decorate=short --color | less -R'
            alias gpr='git pull --rebase'
            alias gcp='git cherry-pick'

            alias k='kubectl'

            autoload -Uz compinit
            fpath=(${opencodeCompletions}/share/zsh/site-functions $fpath)
            compinit
            compdef _opencode opencode2

            eval "$(${lib.getExe pkgs.just} --completions zsh)"

            autoload -U promptinit
            promptinit
            prompt off

            function git_branch_name() {
              local branch
              branch=$(git symbolic-ref HEAD --short 2>/dev/null)
              if [ -n "$branch" ]; then
                echo -n " [%F{red}$branch%f]"
              fi
            }

            function kube_context() {
              local ctx
              ctx=$(kubectl config current-context 2>/dev/null) || return
              local ns
              ns=$(kubectl config view -o jsonpath="{.contexts[?(@.name==\"$ctx\")].context.namespace}" 2>/dev/null)
              echo -n " [%F{magenta}$ctx%f:%F{magenta}''${ns:-default}%f]"
            }

            prompt='[%(!.%F{red}.%F{green})%F{blue}%~%f]$(git_branch_name)$(kube_context) %(!.%F{red}#%f.$) '

            setopt prompt_cr
            setopt prompt_sp
            setopt prompt_subst

            export PROMPT_EOL_MARK=""

            # macOS
            bindkey '^[[7~' beginning-of-line
            bindkey '^[[8~' end-of-line

            # Linux
            bindkey '^[[1;3D' beginning-of-line  # alt+left
            bindkey '^[[1;3C' end-of-line        # alt+right
            bindkey '^[[1;5D' backward-word      # ctrl+left
            bindkey '^[[1;5C' forward-word       # ctrl+right

            # Both
            bindkey '^R' history-incremental-search-backward
            bindkey '^U' kill-whole-line
            bindkey '^Y' yank

            # backspace in viins is vi-backward-delete-char, which saves the
            # deleted text to $CUTBUFFER (vi's unnamed register) and so eats
            # what ^U killed
            bindkey '^?' backward-delete-char
            bindkey '^H' backward-delete-char

            # atuin binds ^R itself, so initialise it after the bindkeys above
            # instead of letting history-incremental-search-backward win.
            eval "$(${lib.getExe pkgs.zoxide} init zsh --cmd j)"
            eval "$(${lib.getExe pkgs.atuin} init zsh --disable-up-arrow)"
          '';
        };
      }
    )
  ];
}
