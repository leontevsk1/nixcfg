{ ... }: {
  flake.nixosModules.virt = { ... }: {
    # KVM/QEMU + virt-manager (виртуалки, напр. win10).
    # Подключение: virt-manager -> qemu:///system (VM живут в /var/lib/libvirt).
    virtualisation.libvirtd.enable = true;

    # Проброс USB-устройств в VM через SPICE без добавления юзера в usb-группу
    virtualisation.spiceUSBRedirection.enable = true;

    programs.virt-manager.enable = true;

    # KSM: дедупликация одинаковых страниц памяти между хостом и VM (как
    # memory ballooning на macOS) — освобождает RAM, пока гость простаивает.
    hardware.ksm.enable = true;

    # Доступ юзера к /dev/kvm (ускорение) и к демону libvirtd
    users.users.leont.extraGroups = [ "libvirtd" "kvm" ];

    # virt-manager по умолчанию открывает qemu:///system, а не пользовательскую
    # сессию (в session-режиме у qemu нет доступа к диску и сети — частая ловушка)
    programs.dconf.profiles.user.databases = [{
      settings."org/virt-manager/virt-manager-connections" = {
        autoconnect = [ "qemu:///system" ];
        uris = [ "qemu:///system" ];
      };
    }];
  };
}
