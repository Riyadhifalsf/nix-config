{ config, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 50000;
      save = 50000;
      path = "$HOME/.zsh_history";
      share = true;
      extended = true;
      ignoreDups = true;
      ignoreSpace = true;
      expireDuplicatesFirst = true;
    };

    shellAliases = {
      # Easier file and directory navigation.
      ls = "eza --group-directories-first";
      ll = "eza -lah --group-directories-first";
      la = "eza -lah --group-directories-first --all";
      tree = "eza --tree --level=2";
      ".." = "cd ..";
      "..." = "cd ../..";

      # Readable file and search tools.
      cat = "bat --paging=never";
      grep = "rg";
      c = "clear";

      # Short Git commands.
      gs = "git status -sb";
      gl = "git log --oneline --decorate --graph -20";
    };

    initExtra = ''
      # Powerlevel10k prompt.
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
      source ${./p10k.zsh}

      # Keep Kitty's titlebar clean instead of leaving the default "zsh" title.
      autoload -Uz add-zsh-hook
      set_kitty_window_title() { print -Pn '\e]0;Kitty\a' }
      add-zsh-hook precmd set_kitty_window_title

      # Faster interactive command entry.
      setopt AUTO_CD
      setopt AUTO_PUSHD
      setopt PUSHD_IGNORE_DUPS
      setopt INTERACTIVE_COMMENTS
      setopt HIST_VERIFY
      setopt HIST_REDUCE_BLANKS

      # Case-insensitive and menu-based tab completion.
      zstyle ':completion:*' menu select
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      zstyle ':completion:*' group-name ""
      zstyle ':completion:*:descriptions' format '%F{cyan}-- %d --%f'

      # Search history using the beginning of the text already typed.
      bindkey '^[[A' history-beginning-search-backward
      bindkey '^[[B' history-beginning-search-forward
      bindkey '^P' history-beginning-search-backward
      bindkey '^N' history-beginning-search-forward

      # Move by whole words with Ctrl+Left / Ctrl+Right.
      bindkey '^[[1;5D' backward-word
      bindkey '^[[1;5C' forward-word
    '';
  };

  # Ctrl+R: fuzzy command history, Ctrl+T: fuzzy file picker,
  # Alt+C: fuzzy directory navigation.
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    defaultOptions = [
      "--height=40%"
      "--layout=reverse"
      "--border"
      "--info=inline"
    ];
  };

  # Jump to frequently used directories with: z directory-name
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
