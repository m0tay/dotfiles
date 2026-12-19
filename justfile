flake_dir := justfile_directory() + "/nix"

# Pick the machine from the OS: nix-darwin on the Mac, NixOS in the Mach VM.
host := if os() == "macos" { "mbpro" } else { "mach" }
rebuild := if os() == "macos" { "darwin-rebuild" } else { "nixos-rebuild" }
kind := if os() == "macos" { "darwinConfigurations" } else { "nixosConfigurations" }
flake := flake_dir + "#" + host

# Show available commands
default:
    @just --list

# Build and activate the configuration
switch:
    sudo {{rebuild}} switch --flake "{{flake}}"

# Build without activating
build:
    {{rebuild}} build --flake "{{flake}}"

# Validate flake outputs and evaluate this machine's configuration
check:
    nix flake check "{{flake_dir}}"
    nix eval --raw "{{flake_dir}}#{{kind}}.{{host}}.config.system.build.toplevel.drvPath"

# Update flake dependencies (does not activate them)
update:
    nix flake update --flake "{{flake_dir}}"

# Update dependencies and apply the configuration
upgrade: update switch

# Show system generations
generations:
    {{rebuild}} --list-generations

# Activate the previous system generation
rollback:
    sudo {{rebuild}} switch --rollback

# Delete generations older than the retention period and collect unused objects
gc keep="14d":
    sudo nix-collect-garbage --delete-older-than "{{keep}}"

# Deduplicate identical files in the Nix store
optimise:
    sudo nix store optimise

# Format Nix configuration files
fmt:
    alejandra "{{flake_dir}}"

# Show system information
info:
    fastfetch

# --- Mach VM (run these on the Mac) ---

vm := "nixos"

# Apply the VM's config from the Mac
[macos]
vm-switch:
    mach -- sudo nixos-rebuild switch --flake "{{flake_dir}}#mach"

# Rebuild the VM from scratch from this flake; keeps the old VM aside (Mac only)
[macos]
vm-recreate confirm="" cpus="4" memory="8192" disk="20":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ "{{confirm}}" != "yes" ]; then
      echo "Recreates the '{{vm}}' VM from Mach's stock NixOS image + this flake."
      echo "VM-only state is lost: unpushed work in ~/code, logins (gh, tailscale), the VM's SSH key."
      echo "Run: just vm-recreate yes"
      exit 1
    fi

    # 1. Keep the old VM aside instead of deleting it (rename needs it stopped)
    if machctl vm inspect {{vm}} >/dev/null 2>&1; then
      machctl vm stop {{vm}} --force || true
      old="{{vm}}-old-$(date +%Y%m%d-%H%M)"
      machctl vm rename {{vm}} "$old"
      echo "Old VM kept as $old (delete later: machctl vm rm $old)"
    fi

    # 2. Fresh VM with the /Users share
    machctl vm create nixos --name {{vm}} --cpus {{cpus}} --memory {{memory}} --disk {{disk}} --share-users
    machctl vm default {{vm}}

    # 3. The stock image logs in as `mach`; apply this config (creates dcnl). `boot`, not
    #    `switch`: switching restarts the Mach agent that carries this very command.
    mach -- sudo git config --system --add safe.directory "{{justfile_directory()}}"
    mach -- sudo nixos-rebuild boot --flake "{{flake_dir}}#mach"
    machctl vm restart {{vm}}

    # 4. New VM, new SSH host key
    ssh-keygen -R {{vm}}.mach.local >/dev/null 2>&1 || true

    mach -- zsh -lc 'echo "user: $(whoami)  shell: $SHELL  host: $(hostname)"'
    echo
    echo "One-time setup left, inside the VM:"
    echo "  sudo tailscale up"
    echo "  gh auth login"
    echo "  cat ~/.ssh/id_ed25519.pub   # add to Codeberg/GitHub as auth + signing key"
    echo "  rustup default stable"

# Pin Mach to another release tag, e.g. `just mach-bump v0.40.0`
mach-bump tag:
    sed -i.bak -e 's|github:m0tay/mach/v[0-9.]*"|github:m0tay/mach/{{tag}}"|' "{{flake_dir}}/flake.nix" && rm "{{flake_dir}}/flake.nix.bak"
    nix flake update mach --flake "{{flake_dir}}"
