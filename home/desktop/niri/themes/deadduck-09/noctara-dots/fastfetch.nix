let
  entry = type: key: {
    inherit type key;
    keyColor = "33";
  };
in
{
  logo = {
    type = "small";
    padding.top = 1;
  };
  display.separator = "  ";
  modules = [
    "break"
    "break"
    (entry "os" "  󰍹 OS")
    (entry "kernel" "  󰌽 Kernel")
    (entry "host" "  󰌢 Machine")
    (entry "packages" "  󰏖 Packages")
    (entry "cpu" "  󰻠 CPU")
    (entry "memory" "  󰑭 Memory")
    {
      type = "disk";
      folders = "/";
      format = "{days} days";
      key = "   age";
      keyColor = "35";
    }
    "break"
    {
      type = "colors";
      symbol = "circle";
    }
    "break"
  ];
}
