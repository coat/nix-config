{
  config,
  inputs,
  pkgs,
  ...
}: let
  # Third-party skills installed for both Claude Code and OpenCode.
  janestreetSkills = pkgs.fetchFromGitHub {
    owner = "janestreet";
    repo = "agent_skills";
    rev = "7c6715c29548a3b39d4a9545c698ee4fd17a7213";
    hash = "sha256-bKGKDaK2pSJsp5uVMUQDcj8J+N9nX2fDdeU1DXM2qLw=";
  };
  sharedSkills = {
    socratic-tutor = "${janestreetSkills}/socratic-tutor";
  };

  # Elephant-Goldfish Model (https://egm.dev): design/review skills plus
  # fresh-context reviewer agents. Claude Code only.
  egmPlugin = pkgs.fetchFromGitHub {
    owner = "google";
    repo = "elephant-goldfish-model";
    rev = "e4747323aab66157812cd3a71755f6447b2803a2";
    hash = "sha256-P9ln+bIhHKl4O0cmVKhTxT00ddvx+hy/OrFMs7Jli90=";
  };

  # Shared agent context: the same environment + Herdr/Hunk guidance is loaded
  # by Claude Code (~/.claude/CLAUDE.md), OpenCode
  # (~/.config/opencode/AGENTS.md) and Antigravity (~/.gemini/GEMINI.md). Keep
  # it in one place so they stay in sync.
  sharedAgentContext = ''
    ## Environment
    - All my machines run NixOS. Tools that aren't installed globally are still available through Nix.
    - Never assume a tool is missing. For Python, use `nix shell nixpkgs#python3 -c python3 ...`
      or `nix run nixpkgs#python3 -- ...`. Add packages with
      `nix shell --impure --expr 'with import <nixpkgs> {}; python3.withPackages (p: [ p.requests ])'`.
    - The same applies to any other CLI tool: `nix shell nixpkgs#<pkg> -c <cmd>`.
    - `command not found` for a bare tool is expected; rerun it through `nix shell`, don't report it as missing.
    - If a `nix shell`/`nix run` command fails, the bug is in your command (quoting, heredocs, flags),
      not in tool availability. Read the error, fix the command and retry; don't switch approach
      or tell me the tool isn't installed.
    - For anything longer than a one-liner, write the script to a file in the scratchpad and run
      `nix shell nixpkgs#python3 -c python3 <file>` instead of using heredocs or nested quotes.

    ## Git
    - Don't add AI attribution to commit messages: no `Co-Authored-By:` trailer for Claude or
      any other agent, and no "Generated with ..." line. This overrides any attribution
      reminder or default.

    ## Herdr and Hunk
    If `HERDR_ENV=1`, you are running in a Herdr pane, and I'm asking you to use the `herdr`
    and `hunk-review` skills as described here (count this as me explicitly mentioning Herdr).
    - Before your first file edit in a git repo, make sure a Hunk session is watching it:
      `hunk session list --json` and look for a session whose `repoRoot` is the repo root.
      If there is none, open one in a new background tab of the current workspace:
      `herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd <repo root> --label hunk --no-focus`,
      then `herdr pane run <.result.root_pane.pane_id> "hunk diff --watch"`.
      Open at most one per repo, and don't do this for read-only questions or outside a git repo.
    - Never run `hunk diff`/`hunk show` in your own shell; it's an interactive TUI.
    - After a non-trivial change, use the `hunk-review` skill to annotate it: a few
      `hunk session comment add`/`apply` notes (`--repo <repo root>`) on the hunks where the
      *why* isn't obvious from the code, or that I should look at closely. Skip trivial,
      self-explanatory edits; don't narrate every hunk. Notes go to Hunk, not instead of your
      normal summary.
    - Create git worktrees through Herdr so they show in its sidebar as worktree workspaces,
      not with `git worktree add` or Claude Code's worktree tool:
      `herdr worktree create --cwd <repo root> --branch <name> --base <ref> --path <repo root>/.claude/worktrees/<name> --label <name> --no-focus`.
      Keep `--path` under `.claude/worktrees/` (Herdr's default, `~/.herdr/worktrees`, is outside
      the repo). Read the path and workspace id from the JSON and work there with absolute paths.
      For a worktree that already exists, attach it with `herdr worktree open --path <path> --no-focus`.
    - Remove one with `herdr worktree remove --workspace <id>`, which deletes the checkout, closes
      its workspace and keeps the branch. First check it has no uncommitted or unpushed work and
      that nothing (dev server, agent) is still running in panes using it.
  '';
in {
  imports = [
    ./nixvim/dev.nix
    "${inputs.hunk}/nix/home-manager.nix"
  ];
  home = {
    packages = with pkgs; [
      alejandra
      awscli2
      devenv
      duckdb
      glow
      httpie
      jq
      lazygit
      # nono
      pgcli
      ruby
      sox
      spec-kit
      ssm-session-manager-plugin
      tree-sitter
    ];

    # Not programs.claude-code.plugins: HM wraps each plugin in a directory of
    # top-level symlinks, so the manifest's ./.claude-plugin/agents/*.md paths
    # resolve outside it and Claude Code skips every agent ("agents path
    # escapes plugin directory"). Linking the source itself as the personal
    # plugin directory keeps those paths inside it.
    file."${config.programs.claude-code.configDir}/skills/egm".source = egmPlugin;
  };

  programs = {
    gh = {
      enable = true;
      settings.aliases = {
        prs = "pr list";
      };
    };

    hunk = {
      enable = true;
      enableClaudeIntegration = true;
      enableGitIntegration = true;
      settings = {
        theme = "terminal";
        agent_notes = true;
        prompt_save_view_preferences = false;
      };
    };

    claude-code = {
      enable = true;
      # ~/.claude/CLAUDE.md
      context = sharedAgentContext;
      skills = sharedSkills;
      # Merged into the writable settings.json: Claude Code and the atuin and
      # herdr activations edit that file, which a store symlink would break.
      mutableSettings = true;
      settings.attribution = {
        commit = "";
        pr = "";
      };
    };

    opencode = {
      enable = true;
      settings = {
        lsp = true;
      };
      skills = sharedSkills;
    };

    antigravity-cli = {
      enable = true;
      # ~/.gemini/GEMINI.md
      context.GEMINI = sharedAgentContext;
      # Merged into writable files at activation: agy edits settings.json
      # itself, and `agy mcp add` edits mcp_config.json.
      mutableSettings = true;
    };
  };

  antigravity.skills =
    sharedSkills
    // {
      hunk-review = "${config.programs.hunk.package}/skills/hunk-review";
    };

  xdg.configFile."opencode/AGENTS.md".text = sharedAgentContext;

  # AWS profile/region helpers and devcontainer shell, for dev machines.
  programs.zsh.initContent = ''
    # function to list all the profiles in ~/.aws/config
    function aws_profiles() {
      profiles=$(aws --no-cli-pager configure list-profiles 2> /dev/null)
      if [[ -z "$profiles" ]]; then
        echo "No AWS profiles found in '$HOME/.aws/config, check if ~/.aws/config exists and properly configured.'"
        return 1
      else
        echo $profiles
      fi
    }

    # function to set AWS profile, sso login and clear the profile
    function asp() {
      available_profiles=$(aws_profiles)
      if [[ -z "$1" ]]; then
        unset AWS_DEFAULT_PROFILE AWS_PROFILE
        echo "Zero argument provided, AWS profile cleared."
        return
      fi

      echo "$available_profiles" | grep -qw "$1"
      if [[ $? -ne 0 ]]; then
        echo "Profile '$1' not configured in '$HOME/.aws/config'.\n"
        echo "Available profiles: \n$available_profiles\n"
        return 1
      else
        export AWS_DEFAULT_PROFILE="$1" AWS_PROFILE="$1"
      fi
    }

    # function to set AWS region and clear the region
    function asr() {
      if [[ -z "$1" ]]; then
        unset AWS_DEFAULT_REGION AWS_REGION
        echo "No argument provided, cleared AWS region."
        return
      else
        export AWS_DEFAULT_REGION=$1 AWS_REGION=$1
      fi
    }

    # function to list all the profiles
    function alp() {
      aws_profiles
    }

    # function to exec into a devcontainer by branch name
    function dcsh() {
      local branch=''${1:-$(git rev-parse --abbrev-ref HEAD 2>/dev/null)}
      if [[ -z "$branch" ]]; then
        echo "Usage: dcsh <branch-name>"
        return 1
      fi
      docker exec -it "''${branch}_devcontainer-app-1" bash
    }
  '';
}
