{
  programs.beets = {
    enable = true;
    settings = {
      directory = "/srv/music/Library";
      plugins = [
        "fetchart"
        "embedart"
        "chroma"
      ];

      # Fix tags and art where the files are. The default would move and
      # rename everything into beets' own folder layout.
      import = {
        copy = false;
        move = false;
        write = true;
        incremental = true;
      };

      fetchart.auto = true;
      embedart.auto = true;
      chroma.auto = true;
    };
  };
}
