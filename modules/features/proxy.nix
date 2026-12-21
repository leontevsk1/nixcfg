{ ... }: {
  # Throne (прокси-клиент, mixed-порт 127.0.0.1:2080) и всё, что нужно для System Proxy.
  flake.nixosModules.proxy = { pkgs, ... }: {
    programs.throne = {
      enable = true;
      tunMode.enable = true;
      # Optional: enable setuid if the default capabilities method fails
      # tunMode.setuid = true;
    };

    environment.systemPackages = with pkgs; [
      glib # gsettings CLI: Throne пишет системный прокси через gsettings (org.gnome.system.proxy), Firefox его читает
      gsettings-desktop-schemas # схемы org.gnome.*: без них gsettings падает с "No schemas installed"
    ];
    environment.pathsToLink = [ "/share/glib-2.0" ];
    programs.dconf.enable = true;

    # DNS роутера (192.168.1.1) отдаёт NXDOMAIN для youtube.com и music.youtube.com.
    # TUN Throne обходит приватные диапазоны (192.168.0.0/16) и не перехватывает
    # запросы к роутеру, поэтому DNS уходил в обход прокси. Публичные резолверы
    # идут через TUN (hijack-dns → remote DNS Throne); 77.88.8.8 — запасной,
    # если Throne не запущен.
    #
    # Не networkmanager.insertNameservers: его dispatcher-скрипт правит
    # /etc/resolv.conf по событию up, а NetworkManager сразу после
    # (dhcp4-change) перезаписывает файл через openresolv — правка теряется.
    # name_servers в openresolv применяется при каждой генерации resolv.conf;
    # DHCP-серверы роутера (192.168.*, fe80::*) убираем из списка.
    networking.resolvconf.extraConfig = ''
      name_servers='1.1.1.1 77.88.8.8'
      name_server_blacklist='192.168.* fe80::*'
    '';
  };
}
