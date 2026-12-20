{ ... }: {
  # Терминальный стек, общий для всех хостов (конфиги — в дотфайлах hyprdev).
  flake.nixosModules.cliTools = { pkgs, ... }: {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      withPython3 = true; # Vivify: URL с кириллицей, в том числе внутри проектной .venv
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
      # Один python3 в PATH: несколько withPackages конкурируют за один и тот же bin/python3.
      (python3.withPackages (ps: [
        ps.pynvim # Vivify: URL с кириллицей
        ps.psutil
        ps.pytest # запуск тестов из Neovim вне .venv
      ]))
      tinymist # LSP + движок live-превью Typst (плагин nvim — typst-preview.nvim в дотфайлах)
      websocat # связь typst-preview.nvim с tinymist
    ];

    environment.variables.TERMINAL = "kitty";
  };
}
