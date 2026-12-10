{ ... }: {
  # Терминальный стек, общий для всех хостов (конфиги — в дотфайлах hyprdev).
  flake.nixosModules.cliTools = { pkgs, ... }: {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
    };

    # yazi: БЕЗ programs.yazi модуля — он всегда экспортирует YAZI_CONFIG_HOME
    # в /nix/store, из-за чего ~/.config/yazi (дотфайлы hyprdev) игнорируется.
    # Чистый пакет читает ~/.config/yazi как обычно.
    environment.systemPackages = with pkgs; [
      kitty
      yazi
      eza
      bat
      fzf
      fd
      ripgrep
      zoxide # zsh: smart cd
      starship # zsh: prompt
      fastfetch
      btop
      lazygit
      git
      yadm # менеджер дотфайлов (XDG: ~/.config/yadm)
      wget
      curl
      jq
      psmisc # killall/pstree
      dnsutils
      marp-cli # презентации из Markdown (marp input.md -o out.pdf/html/pptx)
      vivify # live md-просмотр (viv file.md), плагин nvim — vivify.vim в дотфайлах
      (python3.withPackages (ps: [ ps.pynvim ])) # python3-провайдер nvim: vivify.vim кодирует пути (кириллица) через urllib
      tinymist # LSP + движок live-превью Typst (плагин nvim — typst-preview.nvim в дотфайлах)
      websocat # связь typst-preview.nvim с tinymist
    ];

    environment.variables.TERMINAL = "kitty";
  };
}
