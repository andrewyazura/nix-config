{
  colors = rec {
    sunken = "#1d2021";
    bg = "#282828";
    surface = "#32302f";
    raised = "#3c3836";
    overlay = "#504945";
    muted = "#7c6f64";
    subtle = "#a89984";
    text = "#ebdbb2";
    bright = "#fbf1c7";

    accent = green;
    accentAlt = aqua;

    red = "#fb4934";
    green = "#b8bb26";
    yellow = "#fabd2f";
    blue = "#83a598";
    purple = "#d3869b";
    aqua = "#8ec07c";
    orange = "#fe8019";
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
