{ inputs, ... }: {
  flake.nixosModules.flatpak = { ... }: {
    imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

    # Flatpak — декларативно через nix-flatpak: список приложений ниже
    # синхронизируется при активации (rebuild switch) и по таймеру.
    services.flatpak = {
      enable = true;

      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
      ];

      packages = [
        { appId = "com.usebottles.bottles"; origin = "flathub"; } # Bottles — Wine-префиксы
      ];

      update.onActivation = false; # не тянуть обновления на каждом rebuild
      uninstallUnmanaged = false; # не трогать вручную поставленные flatpak-приложения
    };
  };
}
