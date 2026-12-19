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
