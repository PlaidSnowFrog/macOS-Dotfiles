{ pkgs, ... }: {
  home.packages = [
    pkgs.firefox-bin
    pkgs.iterm2
    pkgs.vscodium
  ];

  # Crucial for Home Manager tracking state compatibility
  home.stateVersion = "26.05"; 
}

