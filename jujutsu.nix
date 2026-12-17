{
  config,
  lib,
  pkgs,
  specialArgs,
  ...
}:
{
  options.ole.jj = {
    gpgSignKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };

    sshSignKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };

    email = lib.mkOption {
      type = lib.types.str;
      default = "git@ole.lol";
    };
  };

  config.programs.jujutsu = {
    enable = true;

    package =
      specialArgs.inputs.jujutsu.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs
        {
          doCheck = false;
        };

    settings = {
      "--scope" = [
        {
          "--when".environments = [
            "AI_AGENT"
            "PI_CODING_AGENT"
            "CODEX_THREAD_ID"
            "ANTIGRAVITY_AGENT"
          ];
          ui.diff-formatter = ":git";
          signing.backend = "none";
        }
      ];

      fsmonitor.backend = "none";
      fsmonitor.watchman.register-snapshot-trigger = false;

      user.name = config.programs.git.settings.user.name;
      user.email = config.ole.jj.email;

      ui.default-command = [
        "log"
        "-r"
        "current_work()"
      ];
      ui.graph.style = "curved";

      ui.diff-formatter = [
        "difft"
        "--width=$width"
        "--color=always"
        "--context=15"
        "$left"
        "$right"
      ];

      git.protect-local-branches = true;

      signing =
        lib.optionalAttrs (lib.isString config.ole.jj.sshSignKey) {
          backend = "ssh";
          key = config.ole.jj.sshSignKey;
        }
        // lib.optionalAttrs (lib.isString config.ole.jj.gpgSignKey) {
          backend = "gpg";
          key = config.ole.jj.gpgSignKey;
        }
        // {
          behavior = "own";
        };

      templates = {
        log = "change_compact";
        log_node = ''
          coalesce(
            if(!self, "🮀"),
            if(current_working_copy, "@"),
            if(root, "┴"),
            if(immutable, "●", "○"),
          )
        '';

        draft_commit_description = ''
          concat(
            coalesce(description, default_commit_description, "\n"),
            surround(
              "\nJJ: This commit contains the following changes:\n", "",
              indent("JJ:     ", diff.stat(72)),
            ),
            "\nJJ: ignore-rest\n",
            diff.git(),
          )
        '';
      };

      template-aliases = {
        "format_short_id(id)" = "id.shortest()";

        "format_short_stat(stat)" = ''
          concat(
            label("diff added", "+" ++ stat.total_added()),
            label("diff removed", "-" ++ stat.total_removed()),
          )
        '';

        change_compact = ''
          if(root,
            format_root_commit(self),
            label(if(current_working_copy, "working_copy"),
              concat(
                separate(" ",
                  format_short_change_id_with_change_offset(self),
                  format_short_commit_id(commit_id),
                  if(empty, label("empty", "(empty)")),
                  if(conflict, label("conflict", "conflict")),
                  bookmarks,
                  tags,
                  working_copies,
                  format_short_signature(author),
                  format_short_stat(self.diff().stat()),
                ) ++ "\n",
                separate(" ",
                  if(description,
                    description.first_line(),
                    label(if(empty, "empty"), description_placeholder),
                  ),
                ) ++ "\n",
              ),
            )
          )
        '';

        change_comfortable = ''change_compact ++ "\n"'';
      };

      aliases = {
        ls = [
          "log"
          "-r"
          "summary()"
        ];
        bo = [ "bookmark" ];
        r = [
          "rebase"
          "--skip-emptied"
          "-d"
          "trunk()"
        ];
        ra = [
          "rebase"
          "--skip-emptied"
          "-d"
          "trunk()"
          "-b"
          "summary()"
        ];
        sq = [
          "squash"
          "--use-destination-message"
        ];
        si = [
          "sq"
          "-i"
        ];
        f = [
          "git"
          "fetch"
        ];
        far = [
          "git"
          "fetch"
          "--all-remotes"
        ];
        p = [
          "git"
          "push"
          "-r"
          "current_work() ~ conflicts()"
        ];
        pa = [
          "git"
          "push"
          "--tracked"
        ];
        par = [
          "util"
          "exec"
          "--"
          "bash"
          "-c"
          ''
            jj git remote list | awk '{print $1}' | xargs -L1 jj pa --remote
          ''
        ];
        pc = [
          "git"
          "push"
          "-c"
          "current_work() ~ empty() ~ conflicts()"
        ];
        pca = [
          "git"
          "push"
          "-c"
          "summary() ~ empty() ~ conflicts()"
        ];
        co = [
          "util"
          "exec"
          "--"
          "bash"
          "-c"
          ''
            jj new "'$0'@origin"
          ''
        ];
        diffz = [
          "diff"
          "--tool"
          "zed"
        ];
        "wrun" = [
          "util"
          "exec"
          "--"
          "fish"
          "${./scripts/jj-workspace-run.fish}"
        ];
        "wshell" = [
          "util"
          "exec"
          "--"
          "fish"
          "${./scripts/jj-workspace-shell.fish}"
        ];
        "wcodex" = [
          "util"
          "exec"
          "--"
          "fish"
          "${./scripts/jj-workspace-codex.fish}"
        ];
      };

      merge-tools.zed = {
        program = "zed";
        diff-args = [
          "--wait"
          "--new"
          "--diff"
          "$left"
          "$right"
        ];
      };

      revsets = {
        log = "..@";
        bookmark-advance-to = ''heads(::@ ~ empty() ~ description("") ~ description(substring:"wip"))'';
      };

      revset-aliases = {
        "top" = "heads(@-:: ~ @)";
        "on_top_trunk(x)" = "trunk()..x";
        "current_work()" = "roots(on_top_trunk(@))::";
        "my_branch_work()" = "(on_top_trunk(bookmarks() ~ trunk()))::";
        "my_anon_work()" = "on_top_trunk(latest(..trunk(), 500):: & mine() & mutable())";
        "summary()" = "my_branch_work() | my_anon_work() | current_work()";
        "my_heads()" = "heads(summary())";
        "next_branch(x)" = "heads(x:: & bookmarks())";
        "prev_branch(x)" = "heads(::x & bookmarks())";
        "branch_contents(x)" = "prev_branch(x-)..next_branch(x)";
      };
    };
  };
}
