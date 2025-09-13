# modules/bevy-shells.nix - Bevy-specific development environments
{ pkgs, android-nixpkgs }:

let
  # Rust toolchain with Android and WebAssembly targets
  rust-toolchain = pkgs.rust-bin.stable.latest.default.override {
    extensions = [ "rust-src" "rust-analyzer" ];
    targets = [
      "aarch64-linux-android"
      "armv7-linux-androideabi"
      "i686-linux-android"
      "x86_64-linux-android"
      "wasm32-unknown-unknown"
    ];
  };

  # Basic cargo configuration for Android - Rust handles the cross-compilation
  cargo-config = pkgs.writeText "cargo-config.toml" ''
    [build]
    incremental = true
    pipelining = true

    [profile.dev]
    opt-level = 1
    debug = true
    incremental = true

    [profile.dev.package."*"]
    opt-level = 3

    [profile.release-android]
    inherits = "release"
    opt-level = "z"
    lto = true
    panic = "abort"
    strip = true
  '';

  # Development scripts
  bevy-tools = pkgs.writeScriptBin "bevy-tools" ''
    #!/bin/sh
    
    # Setup cargo config
    mkdir -p ~/.cargo
    if [ -w ~/.cargo ]; then
      cp ${cargo-config} ~/.cargo/config.toml 2>/dev/null || echo "Note: Using read-only cargo config"
    else
      echo "Note: Cannot write to ~/.cargo, using default config"
    fi
    
    case "$1" in
      "init")
        echo "🚀 Initializing Bevy project..."
        cargo new --lib bevy-mobile-game
        cd bevy-mobile-game
        
        # Create main.rs
        cat > src/main.rs << 'MAINEOF'
use bevy::prelude::*;

fn main() {
    App::new()
        .add_plugins(DefaultPlugins)
        .add_systems(Startup, setup)
        .add_systems(Update, rotate_cube)
        .run();
}

fn setup(
    mut commands: Commands,
    mut meshes: ResMut<Assets<Mesh>>,
    mut materials: ResMut<Assets<StandardMaterial>>,
) {
    // Add a cube using current Bevy 0.16 API
    commands.spawn((
        Mesh3d(meshes.add(Cuboid::new(1.0, 1.0, 1.0))),
        MeshMaterial3d(materials.add(Color::srgb_u8(124, 144, 255))),
        Transform::from_xyz(0.0, 0.5, 0.0),
    ));

    // Add a 3D camera using current API
    commands.spawn((
        Camera3d::default(),
        Transform::from_xyz(-2.0, 2.5, 5.0).looking_at(Vec3::ZERO, Vec3::Y),
    ));

    // Add a light
    commands.spawn((
        PointLight {
            shadows_enabled: true,
            ..default()
        },
        Transform::from_xyz(4.0, 8.0, 4.0),
    ));
}

fn rotate_cube(
    mut query: Query<&mut Transform, (With<Mesh3d>, Without<Camera3d>)>,
    time: Res<Time>,
) {
    for mut transform in &mut query {
        transform.rotate_y(time.delta_secs() * 0.5);
    }
}
MAINEOF

        # Create Cargo.toml
        cat > Cargo.toml << 'CARGOEOF'
[package]
name = "bevy-mobile-game"
version = "0.1.0"
edition = "2021"

[dependencies]
bevy = { version = "0.16.1", default-features = false, features = [
    "bevy_core_pipeline",
    "bevy_render",
    "bevy_asset",
    "bevy_sprite",
    "bevy_text",
    "bevy_ui",
    "bevy_pbr",
    "png",
] }

[target.'cfg(target_arch = "wasm32")'.dependencies]
bevy = { version = "0.16.1", default-features = false, features = [
    "bevy_winit",
    "bevy_render",
    "bevy_core_pipeline",
    "bevy_asset",
    "bevy_sprite",
    "bevy_text",
    "bevy_ui",
    "bevy_pbr",
    "webgl2",
    "png",
] }
wasm-bindgen = "0.2"
web-sys = "0.3"

[target.'cfg(not(target_os = "android"))'.dependencies]
bevy = { version = "0.16.1", default-features = false, features = [
    "bevy_winit",
    "bevy_core_pipeline",
    "bevy_render",
    "bevy_asset",
    "bevy_sprite",
    "bevy_text",
    "bevy_ui",
    "png",
] }

[lib]
name = "bevy_mobile_game"
crate-type = ["cdylib", "rlib"]

[[bin]]
name = "game"
path = "src/main.rs"

[profile.dev]
opt-level = 1

[profile.release-android]
inherits = "release"
opt-level = "z"
lto = true
panic = "abort"
strip = true
CARGOEOF

        # Create index.html for trunk
        cat > index.html << 'HTMLEOF'
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Bevy Mobile Game</title>
    <link data-trunk rel="rust" data-bin="game" />
    <style>
        body {
            margin: 0;
            padding: 0;
            background: #1a1a1a;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            font-family: Arial, sans-serif;
        }
        canvas {
            background: #2a2a2a;
            border-radius: 8px;
            box-shadow: 0 4px 8px rgba(0,0,0,0.3);
        }
        #loading {
            color: white;
            text-align: center;
        }
    </style>
</head>
<body>
    <div id="loading">Loading Bevy Game...</div>
</body>
</html>
HTMLEOF

        echo "✅ Project initialized!"
        ;;
        
      "build")
        TARGET="''${2:-headless}"
        PROFILE="''${3:-dev}"
        
        echo "🔨 Building for $TARGET..."
        
        case "$TARGET" in
          "headless")
            cargo build --profile "$PROFILE"
            ;;
          "web")
            echo "🌐 Building for WebAssembly..."
            cargo build --target wasm32-unknown-unknown --profile release
            ;;
          "android")
            echo "🤖 Building for Android..."
            cargo build --target aarch64-linux-android --profile release-android
            ;;
          *)
            echo "Unknown target: $TARGET"
            echo "Available targets: headless, web, web-serve, android"
            exit 1
            ;;
        esac
        ;;
        
      "targets")
        echo "🎯 Available targets:"
        if command -v rustup >/dev/null 2>&1; then
          echo "Using rustup - installing targets..."
          rustup target add aarch64-linux-android
          rustup target add wasm32-unknown-unknown
        else
          echo "Using Nix-managed Rust toolchain:"
          echo "  ✅ aarch64-linux-android (included)"
          echo "  ✅ wasm32-unknown-unknown (included)"
          echo "  ✅ Host target (included)"
        fi
        ;;
        
      *)
        echo "Bevy Development Helper"
        echo ""
        echo "Commands:"
        echo "  init     Initialize new Bevy project"
        echo "  build    Build project (headless/web/web-serve/android)"
        echo "  targets  Check available targets"
        echo ""
        echo "Examples:"
        echo "  bevy-tools init"
        echo "  bevy-tools build headless"
        echo "  bevy-tools build web"
        ;;
    esac
  '';

in
{
  # Bevy development environment
  bevy = pkgs.mkShell {
    name = "bevy-dev-environment";
    
    nativeBuildInputs = with pkgs; [
      rust-toolchain
      pkg-config
      cmake
      git
      helix
      cargo-watch
      wasm-pack
      bevy-tools
    ];

    buildInputs = with pkgs; [
      alsa-lib
      libxkbcommon
      libGL
      openssl
      zlib
    ] ++ lib.optionals stdenv.isLinux [
      vulkan-loader
      vulkan-headers
      udev
    ];
    
    shellHook = ''
      echo "🦀 Bevy Development Environment Loaded!"
      echo ""
      echo "🌐 Web development: trunk available for WASM serving"
      echo ""
      echo "🚀 Quick start:"
      echo "  bevy-tools init           # Initialize new project"
      echo "  bevy-tools targets        # Check available targets"
      echo "  bevy-tools build headless # Build headless version"
      echo "  bevy-tools build web      # Build for web"
      echo "  trunk serve               # Serve web version with hot reload"
      echo ""
    '';
  };

  # Desktop-only environment
  bevy-desktop = pkgs.mkShell {
    name = "bevy-desktop-environment";
    
    nativeBuildInputs = with pkgs; [
      (pkgs.rust-bin.stable.latest.default.override {
        extensions = [ "rust-src" "rust-analyzer" ];
      })
      pkg-config
      git
      helix
      bevy-tools
    ];

    buildInputs = with pkgs; [
      alsa-lib
      libxkbcommon
      libGL
    ];
    
    shellHook = ''
      echo "🎮 Bevy Desktop Development Environment"
    '';
  };
}

