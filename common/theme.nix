{
  colors = rec {
    bg = "#000000";
    surface = "#05070b";
    raised = "#0c1018";
    overlay = "#192030";
    muted = "#3a4559";
    subtle = "#6e7d96";
    text = "#b4c0d4";
    bright = "#e4eaf5";

    accent = blue;
    accentAlt = "#b9a2ff";

    red = "#f28b9b";
    green = "#8fd4a9";
    yellow = "#ebd38f";
    blue = "#8db0ff";
    pink = "#d7a2f2";
    teal = "#7fd3dc";
    indigo = "#a6b4ff";
  };

  fonts = {
    sans = "Noto Sans CJK JP";
    mono = "JetBrainsMono Nerd Font";
    icons = "JetBrainsMono Nerd Font Propo";
    size = {
      gtk = 11;
      notification = 11;
      bar = 15;
      launcher = 15;
      groupbar = 12;
    };
  };

  radius = {
    window = 10;
    groupbar = 6;
    bar = 12;
    notification = 12;
    popup = 10;
    item = 6;
    badge = 8;
    launcherLarge = 14;
    launcherSmall = 8;
  };

  border = {
    window = 2;
    panel = 1;
  };

  spacing = {
    gutter = 12;
    edge = 10;
    barTop = 8;
    padding = 12;
  };
}
