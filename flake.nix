{
  description = "Example nix-darwin system flake";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    # Nix-Darwin
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # Home Manager
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Nix-Homebrew
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    homebrew-acsandmann = {
      url = "github:acsandmann/homebrew-tap";
      flake = false;
    };
    homebrew-notproton = {
      url = "github:NotProtonNot/homebrew-notproton";
      flake = false;
    };
  };

  outputs = inputs@{ self, nix-darwin, nixpkgs, home-manager, nix-homebrew, homebrew-core, homebrew-cask, homebrew-acsandmann, homebrew-notproton }:
  let
    configuration = { pkgs, config, ... }: {
      # List packages installed in system profile. To search by name, run:
      # $ nix-env -qaP | grep wget
      environment.systemPackages =
        [ pkgs.vim
        pkgs.fzf
        pkgs.starship
        ];

      # Define user coco
      users.users.coco = {
        name = "coco";
        home = "/Users/coco";
      };

      # Home Manager Configuration Module
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        users.coco = import ./home.nix;
      };

      # Homebrew Config
      system.primaryUser = "coco";
   
      nix-homebrew = {
        enable = true;
        user = "coco";
        taps = {
          "homebrew/homebrew-core" = homebrew-core;
          "homebrew/homebrew-cask" = homebrew-cask;
          "acsandmann/homebrew-tap" = homebrew-acsandmann;
          "notprotonnot/homebrew-notproton" = homebrew-notproton;
          
        };
        mutableTaps = false;
      };

      homebrew = {
        enable = true;
        taps = builtins.attrNames config.nix-homebrew.taps;
        casks = import ./casks.nix;
        brews = import ./brews.nix;
        
        onActivation = {
          upgrade = true;     # upgrade outdated brews/casks on each rebuild
          cleanup = "zap";  # uninstall anything not listed in casks.nix/brews.nix
        };
      };

      # Necessary for using flakes on this system.
      nix.settings.experimental-features = "nix-command flakes";

      # Enable alternative shell support in nix-darwin.
      # programs.fish.enable = true;

      # Set Git commit hash for darwin-version.
      system.configurationRevision = self.rev or self.dirtyRev or null;

      # Used for backwards compatibility, please read the changelog before changing.
      # $ darwin-rebuild changelog
      system.stateVersion = 6;

      # The platform the configuration will be used on.
      nixpkgs.hostPlatform = "aarch64-darwin";

      # Allow unfree packages
      nixpkgs.config.allowUnfree = true;

      # Yabai config
      # services.yabai = {
      #   enable = false;
      #   config = {
      #     layout         = "bsp";
      #     external_bar   = "all:32:0";   # leave room for the 32px bar
      #     window_gap     = 6;
      #     top_padding    = 6;
      #     bottom_padding = 6;
      #     left_padding   = 6;
      #     right_padding  = 6;
      #     mouse_follows_focus = "off";
      #     focus_follows_mouse = "off";
      #   };
      #   extraConfig = ''
      #     yabai -m signal --add event=window_focused action="${config.services.sketchybar.package}/bin/sketchybar --trigger window_focus"
      #     yabai -m signal --add event=window_title_changed action="${config.services.sketchybar.package}/bin/sketchybar --trigger window_focus"
      #   '';
      # };

      # services.skhd = {
      #   enable = false;
      #   skhdConfig = ''
      #     # Focus window (vim keys)
      #     alt - h : yabai -m window --focus west
      #     alt - j : yabai -m window --focus south
      #     alt - k : yabai -m window --focus north
      #     alt - l : yabai -m window --focus east

      #     # Swap window
      #     shift + alt - h : yabai -m window --swap west
      #     shift + alt - j : yabai -m window --swap south
      #     shift + alt - k : yabai -m window --swap north
      #     shift + alt - l : yabai -m window --swap east

      #     # Move window to space 1–6
      #     shift + alt - 1 : yabai -m window --space 1
      #     shift + alt - 2 : yabai -m window --space 2
      #     shift + alt - 3 : yabai -m window --space 3
      #     shift + alt - 4 : yabai -m window --space 4
      #     shift + alt - 5 : yabai -m window --space 5
      #     shift + alt - 6 : yabai -m window --space 6

      #     # Focus space 1–6 (needs the scripting addition)
      #     alt - 1 : yabai -m space --focus 1
      #     alt - 2 : yabai -m space --focus 2
      #     alt - 3 : yabai -m space --focus 3
      #     alt - 4 : yabai -m space --focus 4
      #     alt - 5 : yabai -m space --focus 5
      #     alt - 6 : yabai -m space --focus 6

      #     # Layout
      #     alt - f : yabai -m window --toggle zoom-fullscreen
      #     alt - j : yabai -m window --toggle float --grid 4:4:1:1:2:2
      #     alt - r : yabai -m space --rotate 90
      #     alt - e : yabai -m space --balance

      #     # Shortcuts
      #     alt - t : open -a "iterm2"
      #     alt - w : open -a "firefox"
      #     alt - o : open -a "obsidian"
      #   '';
      # };

      # services.jankyborders = {
      #   enable = false;
      #   style = "round";              
      #   width = 6.0;
      #   hidpi = true;                 
      #   active_color = "0xff66ffff";
      #   inactive_color = "0xaa7a5cc7";
      # };

      # # Sketchybar config
      # services.sketchybar = let
      #           battery = pkgs.writeShellScript "battery" ''
      #     BATT=$(pmset -g batt)
      #     PERCENT=$(echo "$BATT" | grep -Eo "[0-9]+%" | cut -d% -f1)

      #     if echo "$BATT" | grep -q "AC Power"; then
      #       ICON="󰂄"; COLOR=0xff66ffff
      #     elif [ "$PERCENT" -ge 80 ]; then
      #       ICON="󰁹"; COLOR=0xff66ffff
      #     elif [ "$PERCENT" -ge 50 ]; then
      #       ICON="󰂀"; COLOR=0xff9d7cd8
      #     elif [ "$PERCENT" -ge 20 ]; then
      #       ICON="󰁽"; COLOR=0xff7a5cc7
      #     else
      #       ICON="󰁺"; COLOR=0xffff5f87
      #     fi

      #     sketchybar --set "$NAME" icon="$ICON" icon.color=$COLOR label="$PERCENT%"
      #   '';

      #   volume = pkgs.writeShellScript "volume" ''
      #     if [ -n "$INFO" ]; then VOL=$INFO
      #     else VOL=$(/usr/bin/osascript -e "output volume of (get volume settings)"); fi

      #     if   [ "$VOL" -ge 60 ]; then ICON=$'\U000F057E'
      #     elif [ "$VOL" -ge 30 ]; then ICON=$'\U000F0580'
      #     elif [ "$VOL" -ge 1 ];  then ICON=$'\U000F057F'
      #     else                         ICON=$'\U000F0581'; fi

      #     sketchybar --set "$NAME" icon="$ICON" label="$VOL%"
      #   '';

      #   window_title = pkgs.writeShellScript "window-title" ''
      #     WINDOW=$(yabai -m query --windows --window 2>/dev/null)
      #     TITLE=$(echo "$WINDOW" | jq -r '.title // ""')
      #     APP=$(echo "$WINDOW" | jq -r '.app // ""')

      #     if [ -z "$TITLE" ]; then TITLE="$APP"; fi
      #     sketchybar --set "$NAME" label="$TITLE"
      #   '';

      #   control_center = pkgs.writeShellScript "control-center" ''
      #     /usr/bin/osascript -e 'tell application "System Events" to tell process "ControlCenter" to click (first menu bar item of menu bar 1 whose description is "Control Centre")' 2>> /tmp/control-center.log
      #   '';

      #   in {
      #   enable = false;
      #   extraPackages = [ pkgs.jq config.services.yabai.package ];
      #   config = ''
      #     sketchybar --bar height=32 position=top color=0xff1e1e2e

      #     sketchybar --default label.font="JetBrainsMono Nerd Font:Bold:14.0" \
      #                          label.color=0xffcdd6f4

      #     i=1
      #     for sid in I II III IV V VI; do
      #       sketchybar --add space space.$i left \
      #                  --set space.$i associated_space=$i \
      #                        icon=$sid \
      #                        icon.padding_left=10 icon.padding_right=10 \
      #                        label.drawing=off \
      #                        background.color=0x40ffffff \
      #                        background.corner_radius=6 \
      #                        background.height=22 \
      #                        background.drawing=off \
      #                        script='sketchybar --set $NAME background.drawing=$SELECTED' \
      #                        click_script="yabai -m space --focus $i"
      #       i=$((i + 1))
      #     done

      #     sketchybar --add event window_focus

      #     sketchybar --add item window_title left \
      #                --set window_title script="${window_title}" \
      #                                   icon.drawing=off \
      #                                   label.max_chars=60 \
      #                                   label.padding_left=12 \
      #                                   label.padding_right=12 \
      #                --subscribe window_title window_focus front_app_switched space_change
          
      #     sketchybar --add item control_center right \
      #                --set control_center icon="󰒓" \
      #                      click_script="${control_center}" \
          
      #     sketchybar --add item gap1 right \
      #                --set gap1 width=8 icon.drawing=off label.drawing=off
 
      #     sketchybar --add item clock right \
      #                --set clock update_freq=1 \
      #                            label.padding_left=10 label.padding_right=10 \
      #                            script='sketchybar --set $NAME label="$(date "+%a %d %b %y  %H:%M:%S")"'

      #     sketchybar --add item gap2 right \
      #                --set gap2 width=8 icon.drawing=off label.drawing=off

      #     sketchybar --add item battery right \
      #                --set battery update_freq=30 script="${battery}" \
      #                              padding_left=8 \
      #                              icon.padding_left=4 icon.padding_right=4 \
      #                              label.padding_right=10 \
      #                --subscribe battery power_source_change system_woke

      #     sketchybar --add item volume right \
      #                --set volume script="${volume}" \
      #                             icon.padding_left=10 icon.padding_right=4 \
      #                             label.padding_right=4 \
      #                --subscribe volume volume_change

      #     sketchybar --add bracket status battery volume \
      #                --set status background.color=0xff313244 \
      #                             background.corner_radius=8 \
      #                             background.height=24 \
      #                             background.border_width=1 \
      #                             background.border_color=0xff45475a

      #     sketchybar --add bracket clock_bracket clock \
      #                --set clock_bracket background.color=0xff313244 \
      #                                    background.corner_radius=8 \
      #                                    background.height=24 \
      #                                    background.border_width=1 \
      #                                    background.border_color=0xff45475a
          
      #     sketchybar --add bracket title_bracket window_title \
      #                --set title_bracket background.color=0xff313244 \
      #                                    background.corner_radius=8 \
      #                                    background.height=24 \
      #                                    background.border_width=1 \
      #                                    background.border_color=0xff45475a
          
      #     sketchybar --update
      #   '';
      # };
      # system.defaults.NSGlobalDomain._HIHideMenuBar = false;
      # fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];


      # zsh config
      programs.zsh = {
        enable = true;
        enableCompletion = true;
        enableAutosuggestions = true;
        enableSyntaxHighlighting = true;
        enableFzfCompletion = true;
        enableFzfHistory = true;

        histSize = 50000;
        histFile = "$HOME/.zsh_history";

        interactiveShellInit = ''
          export ZSH=${pkgs.oh-my-zsh}/share/oh-my-zsh
          export ZSH_CACHE_DIR="$HOME/.cache/oh-my-zsh"
          mkdir -p "$ZSH_CACHE_DIR"

          ZSH_THEME="bira"
          plugins=(git z)

          source $ZSH/oh-my-zsh.sh

          SAVEHIST=50000
          setopt HIST_IGNORE_DUPS SHARE_HISTORY
        '';

        promptInit = "";   
      };

      environment.shellAliases = {
        ll = "ls -lah";
        rebuild = "sudo darwin-rebuild switch --flake /etc/nix-darwin#Riccardos-MacBook-Air";
      };

    };
  in
  {
    # Build darwin flake using:
    # $ darwin-rebuild build --flake .#Riccardos-MacBook-Air
    darwinConfigurations."Riccardos-MacBook-Air" = nix-darwin.lib.darwinSystem {
      modules = [ 
        configuration
        home-manager.darwinModules.home-manager
        nix-homebrew.darwinModules.nix-homebrew
      ];
    };
  };
}
