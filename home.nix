{ config, lib, pkgs, ... }:
{
  home.stateVersion = "24.05";
  # insert home-manager config

  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    jetbrains-mono
    fira-code
    fira-code-symbols
    nerd-fonts.symbols-only
    noto-fonts-emoji
    noto-fonts-color-emoji
    gh
  ];

  programs.git = {
    enable = true;
    userName = "skalamanga";
    userEmail = "skalamanga@users.noreply.github.com";
  
    extraConfig = {
      init.defaultBranch = "main";
      credential.helper = "store";
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion = {
      enable = true;
    };
    syntaxHighlighting.enable = true;
    shellAliases = {
      ll = "ls -al";
      up = "nix-on-droid switch --flake ~/.config/nix-on-droid/#default";
      
      # Development environment shortcuts
      rust-dev = "nix develop ~/.config/nix-on-droid/#rust";
      rust-web = "nix develop ~/.config/nix-on-droid/#rust-web";
      rust-systems = "nix develop ~/.config/nix-on-droid/#rust-systems";
      bevy-dev = "nix develop ~/.config/nix-on-droid/#bevy";
      bevy-desktop = "nix develop ~/.config/nix-on-droid/#bevy-desktop";
    };
  };
  
  programs.starship = {
    enable = true;
  };

  # Enable direnv for auto-entering dev shells
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };
  
# Comment out stylix temporarily to isolate the issue
#  stylix = {
#    enable = true;
#    autoEnable = true;
#    fonts = {
#      emoji = {
#        package = pkgs.noto-fonts-color-emoji;
#        name = "Noto Colour Emoji";
#      };
#    };
#  };
}
