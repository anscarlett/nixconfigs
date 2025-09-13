# modules/rust-shells.nix - Rust development environments
{ pkgs }:

let
  # Base Rust toolchain
  rust-stable = pkgs.rust-bin.stable.latest.default.override {
    extensions = [ "rust-src" "rust-analyzer" ];
  };

  # Rust with common targets
  rust-with-targets = pkgs.rust-bin.stable.latest.default.override {
    extensions = [ "rust-src" "rust-analyzer" ];
    targets = [
      "wasm32-unknown-unknown"
      "aarch64-unknown-linux-musl"
      "x86_64-unknown-linux-musl"
    ];
  };

  # Common Rust development tools
  rust-dev-tools = with pkgs; [
    # Core toolchain
    rust-stable
    
    # Development tools
    cargo-watch
    cargo-edit
    cargo-expand
    cargo-audit
    cargo-outdated
    cargo-flamegraph
    cargo-criterion
    
    # Build tools
    pkg-config
    
    # Editor and utilities
    helix
    git
    fd
    ripgrep
    tokei
  ];

  # Advanced Rust tools for systems programming
  rust-systems-tools = with pkgs; [
    # Cross-compilation
    rust-with-targets
    
    # Advanced tools
    cargo-cross
    cargo-deny
    cargo-udeps
    cargo-machete
    cargo-nextest
    
    # Debugging and profiling
    gdb
    valgrind
    perf-tools
    
    # Build systems
    cmake
    ninja
    meson
  ];

in
{
  # Basic Rust development environment
  rust = pkgs.mkShell {
    name = "rust-dev-environment";
    
    nativeBuildInputs = rust-dev-tools;
    
    buildInputs = with pkgs; [
      # Common system libraries
      openssl
      zlib
    ] ++ lib.optionals stdenv.isLinux [
      # Linux-specific
      pkg-config
    ];
    
    shellHook = ''
      echo "🦀 Rust Development Environment"
      echo ""
      echo "🔧 Rust version: $(rustc --version)"
      echo "📦 Cargo version: $(cargo --version)"
      echo ""
      echo "🚀 Quick commands:"
      echo "  cargo new my-project    # Create new project"
      echo "  cargo watch -x check    # Watch for changes"
      echo "  cargo audit             # Security audit"
      echo ""
      echo "💡 For web development: nix develop .#rust-web"
      echo "💡 For systems programming: nix develop .#rust-systems"
    '';
  };

  # Web/WASM-focused Rust environment
  rust-web = pkgs.mkShell {
    name = "rust-web-environment";
    
    nativeBuildInputs = rust-dev-tools ++ (with pkgs; [
      # Web-specific tools
      wasm-pack
      trunk
      nodejs
      
      # WASM targets
      rust-with-targets
    ]);
    
    buildInputs = with pkgs; [
      openssl
      zlib
    ];
    
    shellHook = ''
      echo "🦀🕸️  Rust Web/WASM Development Environment"
      echo ""
      echo "🎯 WASM target available: wasm32-unknown-unknown"
      echo "📦 Tools: wasm-pack, trunk"
      echo ""
      echo "🚀 Quick commands:"
      echo "  wasm-pack build --target web    # Build for web"
      echo "  trunk serve                     # Serve with hot reload"
      echo "  cargo build --target wasm32-unknown-unknown"
    '';
  };

  # Systems programming Rust environment
  rust-systems = pkgs.mkShell {
    name = "rust-systems-environment";
    
    nativeBuildInputs = rust-systems-tools;
    
    buildInputs = with pkgs; [
      # System libraries
      openssl
      zlib
      systemd
      
      # For embedded/bare metal
      llvm
    ] ++ lib.optionals stdenv.isLinux [
      # Linux development
      linuxHeaders
      glibc.dev
    ];
    
    shellHook = ''
      echo "🦀⚙️  Rust Systems Programming Environment"
      echo ""
      echo "🎯 Targets: x86_64-musl, aarch64-musl, wasm32"
      echo "🔧 Tools: cross-compilation, profiling, debugging"
      echo ""
      echo "🚀 Quick commands:"
      echo "  cargo cross build --target aarch64-unknown-linux-musl"
      echo "  cargo nextest run           # Advanced testing"
      echo "  cargo flamegraph            # Performance profiling"
    '';
  };

  # Minimal Rust environment (for quick tasks)
  rust-minimal = pkgs.mkShell {
    name = "rust-minimal-environment";
    
    nativeBuildInputs = with pkgs; [
      rust-stable
      git
    ];
    
    shellHook = ''
      echo "🦀 Minimal Rust Environment"
      echo "💡 For full development: nix develop .#rust"
    '';
  };
}

