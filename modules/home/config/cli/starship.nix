{ ... }:
let
  # formats prorgamming languages icons
  # "via " + icon + version
  # https://github.com/isabelroses/dotfiles/blob/100df595f2201fa1d9bbc2538d3a5507129060ab/home/isabel/starship.nix#L5
  fmt = symbol: {
    inherit symbol;
    format = "via [$symbol($version )]($style)";
  };
in
{
  programs.starship = {
    enable = true;

    settings = {
      "$schema" = "https://starship.rs/config-schema.json";

      format = "$os $all[╰─▶](237) ";
      character.disabled = true;

      bun = fmt " ";
      lua = fmt " ";
      nodejs = fmt " ";
      php = fmt " ";
      rust = fmt "󱘗 ";
      golang = fmt "";
      c = fmt "";

      nix_shell.symbol = " ";
      package.symbol = "󰏗 ";
      docker_context.symbol = " ";

      git_commit.tag_symbol = "  ";
      hostname.ssh_symbol = " ";
      hostname.format = "in [$ssh_symbol$hostname]($style) ";

      username = {
        show_always = true;
        format = "[$user]($style) ";
      };

      directory = {
        style = "bold sapphire";
        format = "at [$path]($style)[$read_only]($read_only_style) ";
        truncation_symbol = ".../";
        home_symbol = " ";
        read_only = " 󰌾 ";
        read_only_style = "red";

        substitutions = {
          " /.config" = " ";
          " /documents" = "󰈙 ";
          " /downloads" = " ";
          "󰈙 /development" = "󱌢 ";
        };
      };

      git_branch = {
        style = "bold green";
        symbol = " ";
      };

      git_status = {
        style = "bold green";
        format = "([\\[ $conflicted$staged$modified$renamed$deleted$untracked$stashed$ahead_behind\\]]($style) )";

        conflicted = " \${count} ";
        staged = " \${count} ";
        modified = " \${count} ";
        renamed = " \${count} ";
        deleted = " \${count} ";
        untracked = " \${count} ";
        stashed = " \${count} ";
        ahead = " \${count} ";
        behind = " \${count} ";
        diverged = " \${ahead_count} \${behind_count} ";
      };

      os = {
        disabled = false;
        style = "bold text";
        format = "[$symbol]($style)";

        symbols = {
          Arch = " ";
          Debian = " ";
          EndeavourOS = " ";
          Fedora = " ";
          NixOS = " ";
          openSUSE = " ";
          Ubuntu = " ";
          Raspbian = " ";
          Gentoo = " ";
          CentOS = " ";
          Mint = " ";
          Alpine = " ";
          Manjaro = " ";
          Macos = "󰀵 ";
          Linux = " ";
          Windows = " ";
        };
      };

    };
  };
}
