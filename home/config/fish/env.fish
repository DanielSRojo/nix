# --- Environment -------------------------------------------------------------

# Point the docker CLI at podman's socket, so `docker` and anything shelling out
# to it (the pluginetes MCP launchers, for one) drive the podman machine without
# a Docker daemon.
#
# Derived from $TMPDIR instead of hardcoded: podman puts this socket under the
# per-user macOS temp dir, which is what $TMPDIR already holds. Guarded on the
# socket existing so a stopped podman machine leaves DOCKER_HOST unset rather
# than pinning docker to a dead socket and masking whatever context (OrbStack,
# colima) is actually up. No-op on Linux, where TMPDIR is unset.
if set -q TMPDIR
    set -l podman_sock (string trim -r -c / -- $TMPDIR)/podman/podman-machine-default-api.sock
    test -S $podman_sock; and set -gx DOCKER_HOST "unix://$podman_sock"
end

# --- Shell behaviour ---------------------------------------------------------

set -g fish_key_bindings fish_vi_key_bindings

# Suppress the default "Welcome to fish" banner
function fish_greeting
end

# Timestamped history
function history
    builtin history --show-time='%F %T ' $argv
end

# --- Interactive tooling -----------------------------------------------------

if status is-interactive
    command -q kubectl; and kubectl completion fish | source
    command -q helm; and helm completion fish | source
    # Only the tools in ~/.config/mise/config.toml get activated. The shim dir
    # is deliberately kept off PATH: see docs/mise.md in the max repo.
    command -q mise; and mise activate fish | source
end
