{...}: {
  flake.modules.nixos.shell = {
    home-manager.users.daniel.programs.starship = {
      enable = true;
      settings = {
        add_newline = false;
        format = "$directory$git_branch$character";
        directory = {
          style = "blue";
          truncation_length = 3;
          truncate_to_repo = false;
        };
        git_branch = {
          format = "[$branch]($style) ";
          style = "bright-black";
        };
        character = {
          success_symbol = "[❯](bright-black)";
          error_symbol = "[❯](red)";
        };
      };
    };
  };
}
