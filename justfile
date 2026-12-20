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

vm := env("VM_NAME", "nixos")
# The only host folders the VM sees, at the same path (space-separated, `PATH` or `PATH:ro`).
# Shares are fixed when the VM is created; changing them means `just vm-new`.
vm_shares := env("VM_SHARES", home_directory() + "/Downloads:ro")
# The VM keeps its own clone of this repo: it pulls over https (no key needed) and pushes
# over SSH once its key is on the forge. It never sees or writes the Mac's checkout.
vm_repo := env("VM_REPO", "https://github.com/m0tay/dotfiles.git")
vm_push := env("VM_PUSH", "git@github.com:m0tay/dotfiles.git")
vm_ref := env("VM_REF", "main")

# Pull the VM's own clone and apply it
[macos]
vm-switch:
    mach -m {{vm}} -- zsh -lc 'cd ~/code/dotfiles && git pull --ff-only && sudo nixos-rebuild switch --flake ./nix#mach'

# Create the VM from this repo: `yes` replaces an existing one, `keep` renames it aside
[macos]
vm-new mode="" cpus="4" memory="8192" disk="20":
    #!/usr/bin/env bash
    set -euo pipefail
    case "{{mode}}" in
      yes | keep) ;;
      "")
        echo "Creates the '{{vm}}' VM from Mach's NixOS image and {{vm_repo}} ({{vm_ref}})."
        echo "It sees only: {{vm_shares}}"
        echo "If '{{vm}}' already exists:"
        echo "  just vm-new yes    deletes it first"
        echo "  just vm-new keep   renames it to {{vm}}-old-DATE (see just vm-old)"
        echo "VM-only state goes with it: unpushed work in ~/code, logins (gh, tailscale), its SSH key."
        exit 0
        ;;
      *)
        echo "usage: just vm-new [yes|keep] [cpus] [memory] [disk]" >&2
        exit 2
        ;;
    esac

    # 1. Delete the old VM, or keep it aside (both need it stopped)
    if machctl vm inspect {{vm}} >/dev/null 2>&1; then
      machctl vm stop {{vm}} --force >/dev/null 2>&1 || true
      if [ "{{mode}}" = keep ]; then
        old="{{vm}}-old-$(date +%Y%m%d-%H%M)"
        machctl vm rename {{vm}} "$old"
        echo "Old VM kept as $old (delete later: just vm-old-rm $old)"
      else
        machctl vm rm {{vm}}
      fi
    fi

    # 2. Fresh VM that sees only the chosen host folders
    shares=()
    for share in {{vm_shares}}; do shares+=(--share "$share"); done
    machctl vm create nixos --name {{vm}} --cpus {{cpus}} --memory {{memory}} --disk {{disk}} "${shares[@]}"
    machctl vm default {{vm}}

    # 3. The stock image logs in as `mach`; apply this config straight from git (creates
    #    dcnl). `boot`, not `switch`: switching restarts the Mach agent carrying this command.
    mach -m {{vm}} -- sudo nixos-rebuild boot --flake "git+{{vm_repo}}?ref={{vm_ref}}&dir=nix#mach"
    machctl vm restart {{vm}}

    # 4. The VM's own clone, where `just switch` and `just vm-switch` apply from
    mach -m {{vm}} -- zsh -lc 'git clone -q --branch {{vm_ref}} {{vm_repo}} ~/code/dotfiles && git -C ~/code/dotfiles remote set-url --push origin {{vm_push}}'

    # 5. New VM, new SSH host key
    ssh-keygen -R {{vm}}.mach.local >/dev/null 2>&1 || true

    mach -m {{vm}} -- zsh -lc 'echo "user: $(whoami)  shell: $SHELL  host: $(hostname)  dotfiles: $(git -C ~/code/dotfiles log --oneline -1)"'
    echo
    echo "One-time setup left, inside the VM:"
    echo "  sudo tailscale up"
    echo "  gh auth login"
    echo "  cat ~/.ssh/id_ed25519.pub   # add to Codeberg/GitHub as auth + signing key (then git push works)"
    echo "  rustup default stable"

# List VMs kept aside by `just vm-new keep`
[macos]
vm-old:
    @machctl vm ls | awk 'NR == 1 || index($1, "{{vm}}-old-") == 1'

# Delete a VM kept aside, e.g. `just vm-old-rm nixos-old-20261220-1200`
[macos]
vm-old-rm name:
    #!/usr/bin/env bash
    set -euo pipefail
    case "{{name}}" in
      {{vm}}-old-*) ;;
      *) echo "only VMs kept by 'just vm-new keep' ({{vm}}-old-*)" >&2; exit 2 ;;
    esac
    machctl vm stop "{{name}}" --force >/dev/null 2>&1 || true
    machctl vm rm "{{name}}"

# Pin Mach to another release tag, e.g. `just mach-bump v0.40.0`
mach-bump tag:
    sed -i.bak -e 's|github:m0tay/mach/v[0-9.]*"|github:m0tay/mach/{{tag}}"|' "{{flake_dir}}/flake.nix" && rm "{{flake_dir}}/flake.nix.bak"
    nix flake update mach --flake "{{flake_dir}}"
