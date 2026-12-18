{ pkgs, ... }:

{
  programs.zed-editor = {
    enable = true;
    package = pkgs.zed-editor;
    extensions = [
      "nix"
      "toml"
      "catppuccin-icons"
      "basher"
    ];
    extraPackages = with pkgs; [ nixd ];
    userSettings = {
      line_ending = "enforce_lf";
      format_on_save = "on";
      autosave = {
        after_delay = {
          milliseconds = 1000;
        };
      };
      agent_servers = {
        github-copilot-cli = {
          default_config_options = {
            model = "gpt-6-luna";
          };
          type = "registry";
        };
      };
      soft_wrap = "editor_width";
      agent = {
        default_profile = "ask";
        default_model = {
          provider = "zed.dev";
          model = "gpt-6-luna";
          enable_thinking = true;
          effort = "medium";
        };
        favorite_models = [ ];
        model_parameters = [ ];
      };
      agent_ui_font_size = 14.0;
      terminal = {
        font_family = "JetBrainsMono Nerd Font";
        font_weight = 400.0;
        font_size = 13.0;
      };
      project_panel = {
        dock = "right";
      };
      cursor_shape = "block";
      cursor_animation = {
        enabled = false;
      };
      text_rendering_mode = "platform_default";
      markdown_preview = {
        font_size = 12.0;
      };
      agent_buffer_font_size = 12.0;
      inlay_hints = {
        enabled = true;
      };
      icon_theme = {
        mode = "system";
        light = "Catppuccin Frappé";
        dark = "Catppuccin Frappé";
      };
      session = {
        trust_all_worktrees = true;
      };
      ui_font_size = 16.0;
      buffer_font_size = 13.0;
      theme = {
        mode = "dark";
        light = "Gruvbox Light";
        dark = "Gruvbox Dark";
      };
      "experimental.theme_overrides" = {
        syntax = {
          comment = {
            font_style = "italic";
          };
        };
      };
      auto_install_extensions = {
        nix = true;
        toml = true;
      };
      lsp = {
        nixd = {
          settings = {
            nixpkgs = {
              expr = ''import (builtins.getFlake "/home/etheisen/nixos-config").inputs.nixos-raspberrypi.inputs.nixpkgs { }'';
            };
            formatting = {
              command = [
                "nix"
                "fmt"
              ];
            };
            options = {
              nixos = {
                expr = ''(builtins.getFlake "/home/etheisen/nixos-config").nixosConfigurations.capybara.options'';
              };
            };
          };
        };
      };
      languages = {
        Nix = {
          language_servers = [
            "nixd"
            "!nil"
          ];
          formatter = {
            external = {
              command = "nixfmt";
              arguments = [ ];
            };
          };
          format_on_save = "on";
        };
        "Shell Script" = {
          formatter = {
            external = {
              command = "shfmt";
              arguments = [
                "-i"
                "2"
                "-ci"
              ];
            };
          };
          format_on_save = "on";
        };
      };
    };
  };

  # Declaratively manage your Neovim 0.12 + Telescope + LSP config
  xdg.configFile."nvim/init.lua".source = ./nvim/init.lua;
}
