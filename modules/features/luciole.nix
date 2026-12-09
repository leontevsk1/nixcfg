{ inputs, ... }:
{
  flake.nixosModules.luciole =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.luciole.nixosModules.default ];

      programs.luciole.enable = true;
      services.gvfs.enable = true;

      xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

      # Also registers Luciole's session D-Bus services, including FileManager1.
      xdg.portal = {
        extraPortals = [ config.programs.luciole.package ];
        config.niri = {
          # Override the GTK default from programs.niri.useNautilus = false.
          "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
            "luciole"
            "gtk"
          ];
          "org.freedesktop.impl.portal.ScreenCast" = "gnome";
          "org.freedesktop.impl.portal.Screenshot" = "gnome";
        };
      };

      environment.systemPackages = with pkgs; [
        file-roller # keep the separate archive GUI and existing archive MIME handlers
        wsdd # GVfs network discovery (wsdd://)
        papirus-folders # local Papirus folder-icon customization
      ];
    };
}
