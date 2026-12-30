_:

{
  programs.jujutsu = {
    enable = true;

    settings = {
      # Work identities override this from the untracked ~/.config/jj/conf.d/.
      user = {
        name = "Daniel S. Rojo";
        email = "danielsrojo@protonmail.com";
      };

      revset-aliases = {
        "immutable_heads()" =
          "builtin_immutable_heads() | bookmarks(regex:'^(main|master|develop)$') | remote_bookmarks(regex:'^(main|master|develop)$')";
        "closest_bookmark(to)" = "heads(::to & bookmarks())";
        "trunk()" =
          ''latest(remote_bookmarks(exact:"master", remote=exact:"origin") | remote_bookmarks(exact:"develop", remote=exact:"origin") | remote_bookmarks(exact:"main", remote=exact:"origin") | root())'';
      };

      # "chore(scope): My message!" -> "chore/my-message"
      template-aliases."conventional_bookmark(desc)" = ''
        desc.first_line().lower()
          .replace(regex:'/+', '-')
          .replace(regex:'^([a-z]+)(\([^)]*\))?!?:\s*', '${"$"}{1}/')
          .replace(regex:'[^a-z0-9/]+', '-')
          .substr(0, 60)
          .replace(regex:'^-+|-+$', ''')
      '';

      templates.git_push_bookmark = ''
        if(conventional_bookmark(description),
          conventional_bookmark(description),
          "push-" ++ change_id.short())
      '';

      git.auto-local-bookmark = false;

      ui = {
        diff-formatter = ":git";
        pager = "delta";
      };

      aliases = {
        clone = [
          "git"
          "clone"
        ];
        fetch = [
          "git"
          "fetch"
          "--all-remotes"
        ];
        push = [
          "git"
          "push"
        ];
        l = [
          "log"
          "-r"
          "::@ | @::"
        ];
        ll = [
          "log"
          "-r"
          "all()"
          "--limit"
          "40"
        ];
        d = [ "diff" ];
        desc = [ "describe" ];
        amend = [ "squash" ];
        tug = [
          "bookmark"
          "move"
          "--from"
          "closest_bookmark(@-)"
          "--to"
          "@-"
        ];
      };
    };
  };
}
