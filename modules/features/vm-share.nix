{ ... }: {
  flake.nixosModules.vmShare = { ... }: {
    # Общая папка хост <-> VM (Thunar <-> Explorer) через Samba, видна VM
    # как \\192.168.122.1\vmshare. Слушает только на virbr0 (сеть libvirt) и
    # localhost — наружу в домашнюю сеть не торчит.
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
          "interfaces" = "virbr0 lo";
          "bind interfaces only" = "yes";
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
