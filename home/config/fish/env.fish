# Point the docker CLI at podman's socket. It lives under $TMPDIR (unset on
# Linux). The socket test keeps a stopped podman machine from pinning docker to
# a dead socket and masking another context (OrbStack, colima).
if set -q TMPDIR
    set -l podman_sock (string trim -r -c / -- $TMPDIR)/podman/podman-machine-default-api.sock
    test -S $podman_sock; and set -gx DOCKER_HOST "unix://$podman_sock"
end

set -g fish_key_bindings fish_vi_key_bindings

# Suppress the default "Welcome to fish" banner
function fish_greeting
end

function history
    builtin history --show-time='%F %T ' $argv
end

if status is-interactive
    command -q kubectl; and kubectl completion fish | source
    command -q helm; and helm completion fish | source
    command -q mise; and mise activate fish | source
end
