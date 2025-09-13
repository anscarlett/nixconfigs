# Nix-on-Droid Development Environment Cheatsheet

## Quick Commands

### System Management
```bash
up                    # Apply configuration changes (alias for nix-on-droid switch --flake ~/.config/nix-on-droid/#default)
ll                    # List files (alias for ls -al)
```

### Development Environments
```bash
# Rust Development
rust-dev              # General Rust development environment
rust-web               # Web/WASM focused Rust environment  
rust-systems           # Systems programming Rust environment
nix develop .#rust-minimal  # Minimal Rust (no alias)

# Bevy Game Development
bevy-dev               # Full Bevy + Android SDK environment
bevy-desktop           # Bevy desktop-only environment (lighter)
```

## Development Shells Overview

### Rust Environments

| Shell | Purpose | Key Tools |
|-------|---------|-----------|
| `rust` | General Rust development | stable rust, cargo tools, basic dev setup |
| `rust-web` | Web/WASM development | wasm-pack, trunk, nodejs, wasm targets |
| `rust-systems` | Systems programming | cross-compilation, debugging tools, musl targets |
| `rust-minimal` | Quick tasks | just rust + git |

### Bevy Environments

| Shell | Purpose | Key Tools |
|-------|---------|-----------|
| `bevy` | Full mobile game dev | Bevy + Android SDK/NDK, all targets |
| `bevy-desktop` | Desktop-only development | Bevy without Android overhead |

## Bevy Development Commands

*Available inside `bevy-dev` or `bevy-desktop` shells:*

```bash
# Project Management
bevy-dev init                    # Initialize new Bevy project
bevy-dev clean                   # Clean build artifacts

# Building
bevy-dev build                   # Build for desktop
bevy-dev build android          # Build for Android (aarch64)
bevy-dev build android-all      # Build for all Android targets

# Development
bevy-dev watch                   # Watch mode with hot reload
bevy-dev test                    # Run tests and linting

# Deployment
bevy-dev deploy "commit msg"     # Git commit and push
```

## File Structure

```
~/.config/nix-on-droid/
├── flake.nix                 # Main flake configuration
├── nix-on-droid.nix         # System configuration
├── home.nix                  # Home Manager configuration
└── modules/
    ├── rust-shells.nix       # Rust development environments
    └── bevy-shells.nix       # Bevy development environments
```

## Rust Targets Available

### Standard Targets (in `rust-dev`)
- Host: `aarch64-unknown-linux-gnu`

### Web Targets (in `rust-web`) 
- WASM: `wasm32-unknown-unknown`
- Musl: `aarch64-unknown-linux-musl`, `x86_64-unknown-linux-musl`

### Android Targets (in `bevy-dev`)
- `aarch64-linux-android` (64-bit ARM)
- `armv7-linux-androideabi` (32-bit ARM)
- `i686-linux-android` (32-bit x86)
- `x86_64-linux-android` (64-bit x86)

## Environment Variables (in Bevy shells)

```bash
$ANDROID_SDK_ROOT    # Android SDK location
$ANDROID_NDK_ROOT    # Android NDK location  
$NDK_HOME           # Alternative NDK path
```

## Package Management

### System Packages (always available)
- `vim`, `neovim` - Text editors
- `git` - Version control
- `starship` - Shell prompt
- Zsh with completions and syntax highlighting

### Development Packages (in shells only)
- Rust toolchains with specific targets
- Android SDK/NDK (in Bevy shells)
- Build tools (cmake, ninja, pkg-config)
- Cargo extensions (watch, edit, audit, etc.)

## Updating Configuration

1. Edit configuration files
2. Run `up` to apply changes
3. Enter development shell: `rust-dev` or `bevy-dev`

## Troubleshooting

### Common Issues
- **Channel warnings**: Harmless, can be ignored
- **Android builds fail**: Ensure you're in `bevy-dev` shell with Android SDK
- **Missing targets**: Check `rustup target list --installed` in the shell

### Reset/Clean
```bash
bevy-dev clean              # Clean Rust build artifacts
nix-collect-garbage         # Clean Nix store
nix-collect-garbage -d      # Deep clean (removes old generations)
```

## Notes

- **Development shells**: Isolated environments, don't affect system packages
- **Android development**: Requires `bevy-dev` shell for full SDK access
- **Cross-compilation**: Configured automatically in appropriate shells

