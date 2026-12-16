# Include custom scripts in $PATH
export PATH="$PATH:$HOME/.local/bin"

# SSH with TPM
# ⚠️ DA VERIFICARE: ssh-tpm-agent è configurato da qualche parte?
# Se no, questo blocco è codice morto (nessun danno, ma inutile).
# Decommenta se configuri ssh-tpm-agent.
# [[ -z "$SSH_AUTH_SOCK" && -S "$XDG_RUNTIME_DIR/ssh-tpm-agent.sock" ]] &&
#     export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-tpm-agent.sock"

# Pixel-perfect Firefox touchpad scrolling
export MOZ_USE_XINPUT2=1

# Fix Java application renders as a plain gray box
export _JAVA_AWT_WM_NONREPARENTING=1

# fzf
export FZF_DEFAULT_COMMAND='fd --type file --hidden --exclude .git --strip-cwd-prefix'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS='--color=16 --layout=reverse --cycle'

# AI agents
export PI_OFFLINE=1

# === RIMOSSI ===
# Go: GOPATH (go rimosso)
# Rust: CARGO_HOME (cargo rimosso)
# Vim/nvim: EDITOR, VISUAL, MANPAGER (neovim rimosso; usa nano)
# OPENCODE_ENABLE_EXA (opencode non è tra gli agenti tenuti)

# nano come EDITOR di sistema
export EDITOR=nano
export VISUAL=nano
