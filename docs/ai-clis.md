# AI CLIs come from llm-agents.nix

`claude-code` and `opencode` ship several releases a week, which nixpkgs lags
behind. Both come from [llm-agents.nix](https://github.com/numtide/llm-agents.nix),
which updates its packages daily. `flake.lock` pins the revision, so a version
changes only when the input is updated.

```sh
just update        # every input, or on max: the inputs that host uses
nix flake update llm-agents && just switch   # only these two tools
```

Their wrappers turn off the self-updaters, so no setting in `~/.claude.json` is
needed to keep Claude Code from installing a second copy of itself.

Numtide's binary cache is not configured. Both packages wrap upstream's prebuilt
binaries, so building them locally is cheap, and there is no extra signing key to
trust.

## OpenCode configuration

[`home/opencode.nix`](../home/opencode.nix) declares the OpenCode settings, CLI
settings and global `AGENTS.md`. The files are read-only links into the Nix
store, so a change made from the TUI cannot be saved. Edit the module and run
`just switch`.

Servers that need credentials or belong to work stay out of this repository, in
`~/.config/opencode/opencode.jsonc`.
