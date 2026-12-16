{ ... }: {
  programs.codex = {
    enable = true;
    package = null;
    context = ./agent-instructions.md;
  };
}
