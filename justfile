host := "Douglass-MacBook-Pro"
flake_dir := justfile_directory() + "/nix"
flake := flake_dir + "#" + host

# Show available commands
default:
    @just --list

# Build and activate the configuration
switch:
    sudo darwin-rebuild switch --flake "{{flake}}"

# Build without activating
build:
    darwin-rebuild build --flake "{{flake}}"

# Validate flake outputs and evaluate the macOS system configuration
check:
    nix flake check "{{flake_dir}}"
    nix eval --raw "{{flake_dir}}#darwinConfigurations.{{host}}.system.drvPath"

# Update flake dependencies (does not activate them)
update:
    nix flake update --flake "{{flake_dir}}"

# Update dependencies and apply the configuration
upgrade: update switch

# Show system generations
generations:
    darwin-rebuild --list-generations

# Activate the previous system generation
rollback:
    sudo darwin-rebuild switch --rollback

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

