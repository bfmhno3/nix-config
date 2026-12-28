let
  entry = type: key: keyColor: { inherit type key keyColor; };
in
{
  logo = {
    type = "small";
    padding.top = 1;
  };
  display.separator = "  ";
  modules = [
    "break"
    {
      type = "custom";
      format = "{#36}nixos workstation";
    }
    "separator"
    (entry "os" "os      " "blue")
    (entry "kernel" "kernel  " "blue")
    (entry "uptime" "uptime  " "green")
    (entry "packages" "packages" "green")
    (entry "shell" "shell   " "yellow")
    (entry "wm" "wm      " "yellow")
    (entry "terminal" "terminal" "magenta")
    (entry "terminalfont" "font    " "magenta")
    (entry "cpu" "cpu     " "cyan")
    (entry "gpu" "gpu     " "cyan")
    (entry "memory" "memory  " "red")
    (entry "disk" "disk    " "red" // { folders = "/"; })
    (entry "battery" "battery " "blue")
    "break"
    "colors"
  ];
}
