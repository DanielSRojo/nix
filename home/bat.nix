_:

{
  programs.bat = {
    enable = true;

    config = {
      theme-light = "GitHub-Light-High-Contrast";
      theme-dark = "Ayu-Dark";
    };

    themes =
      let
        theme = name: {
          src = ./config/bat-themes;
          file = "${name}.tmTheme";
        };
      in
      {
        Ayu-Dark = theme "Ayu-Dark";
        Flexoki-Light = theme "Flexoki-Light";
        GitHub-Light-High-Contrast = theme "GitHub-Light-High-Contrast";
      };
  };
}
