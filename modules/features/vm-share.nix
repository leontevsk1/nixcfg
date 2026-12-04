{ ... }: {
  flake.nixosModules.vmShare = { ... }: {
    # Общая папка хост <-> VM (Thunar <-> Explorer) через Samba, видна VM
    # как \\192.168.122.1\vmshare. Доступ ограничен ACL (hosts allow/deny) +
    # NixOS firewall (virbr0 в trustedInterfaces, остальные интерфейсы
    # закрыты) — наружу в домашнюю сеть не торчит.
    #
    # Важно: НЕ привязываемся к interfaces=virbr0 (bind interfaces only) —
    # этот бридж создаётся динамически самим libvirtd при старте сети
    # default, которая поднимается лениво (по факту первого запуска VM), а
    # не сразу при загрузке. Если smbd/nmbd стартуют раньше virbr0, nmbd
    # зависает на 90с и падает по таймауту, а smbd слушает только lo —
    # именно это стало причиной "шара упала после перезагрузки".
    systemd.tmpfiles.rules = [
      "d /home/leont/VMShare 0755 leont users - -"
    ];

    services.samba = {
      enable = true;
      settings = {
        global = {
          "workgroup" = "WORKGROUP";
          "netbios name" = "tecno";
          "security" = "user";
          "server min protocol" = "SMB2";
          "hosts allow" = "192.168.122.0/24 127.0.0.1";
          "hosts deny" = "0.0.0.0/0";
        };
        vmshare = {
          path = "/home/leont/VMShare";
          browseable = "yes";
          "read only" = "no";
          "valid users" = "leont";
          "force user" = "leont";
          "force group" = "users";
          "create mask" = "0664";
          "directory mask" = "0775";
        };
      };
    };

    # Обнаружение по имени в проводнике Windows (Network -> tecno)
    services.samba-wsdd.enable = true;
  };
}
