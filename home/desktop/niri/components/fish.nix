{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.myHome.desktop.niri.components.fish;
  shell = config.myHome.desktop.hyprland.components.shell;
  theme = "ech678/Nyxuri";
in
{
  options.myHome.desktop.niri.components.fish = {
    enable = lib.mkEnableOption "Nyxuri fish configuration";
    theme = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ theme ]);
      default = null;
    };
  };

  config = lib.mkIf (cfg.enable && cfg.theme == theme) {
    assertions = [
      {
        assertion = !(shell.enable && shell.theme == "end-4/dots-hyprland");
        message = "Nyxuri fish and end-4 shell both manage ~/.config/fish";
      }
    ];
    programs.fish = {
      enable = true;
      plugins = [
        {
          name = "autopair";
          src = pkgs.fishPlugins.autopair.src;
        }
        {
          name = "fzf-fish";
          src = pkgs.fishPlugins.fzf-fish.src;
        }
      ];
      shellInit = ''
        fish_add_path -g -m "$HOME/.local/bin"
        set -q PROXY_ADDR; or set -g PROXY_ADDR 127.0.0.1:7890
      '';
      # kitty keeps its scrollback on a plain clear.
      shellAliases = lib.genAttrs [
        "clear"
        "celar"
        "claer"
      ] (_: "printf '\\033[2J\\033[3J\\033[1;1H'");
      functions = {
        fish_greeting = "";
        custom_tab_complete = {
          description = "Accept the autosuggestion, or complete when there is none";
          body = ''
            if commandline --showing-suggestion
              commandline -f accept-autosuggestion
            else
              commandline -f complete
            end
          '';
        };
        # fzf.fish binds Ctrl+V to variable search; user bindings load after plugin bindings.
        fish_user_key_bindings = ''
          bind \t custom_tab_complete
          bind \cv fish_clipboard_paste
          bind -M insert \cv fish_clipboard_paste
        '';
        proxy_on = {
          description = "Enable the terminal proxy; accepts a port or an address";
          body = ''
            set -l addr $PROXY_ADDR
            if set -q argv[1]
              if string match -qr '^\d+$' -- $argv[1]
                set addr 127.0.0.1:$argv[1]
              else
                set addr $argv[1]
              end
            end
            for var in http_proxy https_proxy HTTP_PROXY HTTPS_PROXY
              set -gx $var http://$addr
            end
            for var in all_proxy ALL_PROXY
              set -gx $var socks5://$addr
            end
            echo "[+] 终端代理已开启 (Proxy: $addr)"
          '';
        };
        proxy_off = {
          description = "Disable the terminal proxy";
          body = ''
            set -e http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY
            echo "[-] 终端代理已关闭"
          '';
        };
        proxy_status = {
          description = "Show proxy variables, connectivity and public IP";
          body = ''
            echo "--- 代理环境变量 (Proxy Env) ---"
            for var in http_proxy https_proxy all_proxy HTTP_PROXY HTTPS_PROXY ALL_PROXY
              if set -q $var
                echo "$var: "$$var
              else
                echo "$var: [未设置]"
              end
            end
            echo
            echo "--- 连通性测试 (Connectivity) ---"
            for site in google.com github.com
              set -l result (curl -I -s --connect-timeout 3 -o /dev/null -w '%{http_code} %{time_total}' https://$site | string split ' ')
              if contains -- "$result[1]" 200 301 302
                echo "$site: 成功 (HTTP $result[1], $result[2] s)"
              else
                echo "$site: 失败"
              end
            end
            echo
            echo "--- IP 地理位置 (IP Location) ---"
            curl -s --connect-timeout 3 -m 3 cip.cc | head -n 3
          '';
        };
        ask_agy = ''
          proxy_on
          agy $argv
        '';
      };
    };
    # Replaces a file left by the end-4 shell component during a desktop switch.
    xdg.configFile."fish/config.fish".force = true;
    home.packages =
      lib.optionals (!config.myHome.core.packages.enable) [
        pkgs.fzf
        pkgs.fd
      ]
      ++ lib.optional (!config.myHome.core.bat.enable) pkgs.bat;
  };
}
