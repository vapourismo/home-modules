{
  programs.antigravity-cli = {
    enable = true;
    package = null;
    context.AGENTS = ./agent-instructions.md;
  };

  programs.zsh = {
    enable = true;
    package = null;
    envExtra = ''
      if [[ -n "''${ANTIGRAVITY_AGENT:-}" ]]; then
        export CARGO_TERM_QUIET=true
      fi
    '';
  };
}
