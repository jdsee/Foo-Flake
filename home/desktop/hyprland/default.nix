{ pkgs, lib, config, ... }:
let
  # executables
  brightnessctl = lib.getExe pkgs.brightnessctl;
  firefox = lib.getExe pkgs.firefox;
  flameshot = lib.getExe pkgs.flameshot;
  ghostty = lib.getExe pkgs.ghostty;
  hyprlock = lib.getExe pkgs.hyprlock;
  jq = lib.getExe pkgs.jq;
  kanshi = lib.getExe pkgs.kanshi;
  nm-applet = lib.getExe pkgs.networkmanagerapplet;
  nu = lib.getExe pkgs.nushell;
  pamixer = lib.getExe pkgs.pamixer;
  pkill = lib.getExe' pkgs.procps "pkill";
  playerctl = lib.getExe pkgs.playerctl;
  rofi = lib.getExe pkgs.rofi;
  waybar = lib.getExe pkgs.waybar;
  ytmdesktop = lib.getExe pkgs.ytmdesktop;

  openOrLaunchYoutubeMusic = pkgs.writeShellScript "open-or-launch-youtube-music" ''
    class="youtube-music-desktop-app"
    if hyprctl clients -j | grep -q "\"class\": \"$class\""; then
      hyprctl dispatch "hl.dsp.workspace.toggle_special('music')"
    else
      # Native Wayland ozone crashes the renderer: no Vulkan driver here.
      hyprctl dispatch "hl.dsp.exec_cmd('${ytmdesktop} --ozone-platform=x11')"
      hyprctl dispatch "hl.dsp.workspace.toggle_special('music')"
      # App restores its saved bounds after map, overriding the size rule.
      for _ in $(seq 50); do
        hyprctl clients -j | grep -q "\"class\": \"$class\"" && break
        sleep 0.2
      done
      read -r w h < <(hyprctl monitors -j | ${jq} -r '.[] | select(.focused) | "\(.width / .scale * 0.715 | floor) \(.height / .scale * 0.75 | floor)"')
      hyprctl dispatch "hl.dsp.window.resize({ x = $w, y = $h, window = 'class:$class' })"
      hyprctl dispatch "hl.dsp.window.center({ window = 'class:$class' })"
    fi
  '';

  # config
  zmkKbOptions = "ctrl:nocaps,grp:alt_space_toggle,shift:both_capslock_cancel";
in
{
  imports = [
    ./waybar.nix
    # ./ashell.nix
  ];

  # Hyprland
  # ══════════════════════════════════════════════════════════════
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    settings = {
      config = {
        general = {
          gaps_in = 0;
          gaps_out = 0;
          border_size = 3;
          col = {
            active_border = "rgba(ffac00ee)";
            inactive_border = "rgba(3b3b3baa)";
          };
        };

        animations.enabled = false;

        input = {
          natural_scroll = true;
          kb_options = "ctrl:nocaps,grp:alt_space_toggle,altwin:swap_alt_win,shift:both_capslock_cancel";
          kb_layout = "us";
          repeat_rate = 42;
          repeat_delay = 420;
          touchpad = {
            natural_scroll = true;
            tap_to_click = true;
          };
        };
      };

      env._args = [ "ELECTRON_OZONE_PLATFORM_HINT" "auto" ];

      window_rule = [
        {
          match = {
            class = "^(firefox)$";
            title = "^(Extension: \\(Bitwarden Password Manager\\).*)$";
          };
          float = true;
          center = true;
          size = "500 650";
        }
        {
          match.title = "^(flameshot)$";
          float = true;
          center = true;
          size = "60% 60%";
        }
        {
          match.class = "^(youtube-music-desktop-app)$";
          float = true;
          center = true;
          size = "71.5% 75%";
          workspace = "special:music";
        }
      ];

      workspace_rule =
        # Primary monitor (workspaces 1-6)
        (map (n: { workspace = toString n; monitor = "desc:${config.monitors.primary}"; }) [ 1 2 3 4 5 6 ])
        # Secondary monitor (workspaces 7-10)
          ++ (map (n: { workspace = toString n; monitor = "desc:${config.monitors.secondary}"; }) [ 7 8 9 10 ]);

      device = [
        # some input configurations clash with custom keymap on Hillside board
        # EurKEY: US base, umlauts on AltGr (matches the firmware's US keycodes)
        { name = "zmk-project-hillside46-keyboard"; kb_options = zmkKbOptions; kb_layout = "eu"; }
        { name = "hillside46-keyboard"; kb_options = zmkKbOptions; kb_layout = "eu"; }
      ];
    };

    extraLuaFiles."binds" = ''
      local mainMod = "SUPER"

      -- Startup
      -- ══════════════════════════════════════════════════════════════
      hl.on("hyprland.start", function()
        hl.exec_cmd("systemctl --user set-environment XDG_CURRENT_DESKTOP=Hyprland")
        hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
        hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
        hl.exec_cmd("systemctl --user restart xdg-desktop-portal")

        hl.exec_cmd("${waybar}")
        hl.exec_cmd("${nm-applet}")
        hl.exec_cmd("${flameshot}")
        hl.exec_cmd("${kanshi}")
      end)

      -- General
      -- ══════════════════════════════════════════════════════════════
      -- Close window (double-press within 1s to confirm)
      local closeArmed = false
      hl.bind(mainMod .. " + X", function()
        if closeArmed then
          closeArmed = false
          hl.dispatch(hl.dsp.window.close())
        else
          closeArmed = true
          hl.notification.create({ text = "Press again to close", timeout = 1000 })
          hl.timer(function() closeArmed = false end, { timeout = 1000, type = "oneshot" })
        end
      end)
      hl.bind(mainMod .. " + G", hl.dsp.window.fullscreen())
      hl.bind(mainMod .. " + CTRL + F", hl.dsp.window.float({ action = "toggle" }))
      -- hl.bind(mainMod .. " + ALT + ESCAPE", hl.dsp.exit())
      hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("${hyprlock} --grace 5"))

      -- Kill a stuck rofi (e.g. pinentry-rofi hanging on a missing YubiKey)
      hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.exec_cmd("${pkill} -x rofi"))

      -- Applications
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("${ghostty}"))
      hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("${firefox}"))
      hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("${openOrLaunchYoutubeMusic}"))

      -- Launchers
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("${rofi} -show drun"))
      hl.bind(mainMod .. " + CTRL + Space", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-gopass.nu}"))
      hl.bind(mainMod .. " + CTRL + V", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-nm.nu} vpn"))
      hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-nm.nu} wifi"))
      hl.bind(mainMod .. " + CTRL + P", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-proxy.nu}"))
      hl.bind(mainMod .. " + CTRL + B", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-bt.nu}"))
      hl.bind(mainMod .. " + CTRL + O", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-audio.nu} output"))
      hl.bind(mainMod .. " + CTRL + I", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-audio.nu} input"))
      hl.bind(mainMod .. " + CTRL + E", hl.dsp.exec_cmd("${rofi} emoji"))

      -- Misc.
      -- ══════════════════════════════════════════════════════════════
      -- TODO: new keymap
      -- hl.bind(mainMod .. " + CTRL + E", hl.dsp.exec_cmd("$XDG_CONFIG_HOME/hypr/misc/nvim-input"))
      -- hl.bind(mainMod .. " + ALT + E", hl.dsp.exec_cmd("$XDG_CONFIG_HOME/hypr/misc/nvim-edit"))
      -- hl.bind(mainMod .. " + CTRL + U", hl.dsp.exec_cmd("espanso cmd toggle"))

      -- Focus
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
      hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
      hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
      hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
      hl.bind(mainMod .. " + Tab", hl.dsp.window.cycle_next())
      hl.bind(mainMod .. " + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }))

      -- Move windows
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
      hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
      hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
      hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

      -- Resize windows
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.resize({ x = -100, y = 0, relative = true }))
      hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.resize({ x = 0, y = -100, relative = true }))
      hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.resize({ x = 0, y = 100, relative = true }))
      hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.resize({ x = 100, y = 0, relative = true }))

      -- Resize mode
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + CTRL + R", hl.dsp.submap("resize"))
      hl.define_submap("resize", function()
        hl.bind("H", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { repeating = true })
        hl.bind("J", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), { repeating = true })
        hl.bind("K", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), { repeating = true })
        hl.bind("L", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), { repeating = true })
        hl.bind("escape", hl.dsp.submap("reset"))
        hl.bind("Return", hl.dsp.submap("reset"))
      end)

      -- Workspaces
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + q", hl.dsp.focus({ workspace = "1" }))
      hl.bind(mainMod .. " + w", hl.dsp.focus({ workspace = "2" }))
      hl.bind(mainMod .. " + e", hl.dsp.focus({ workspace = "3" }))
      hl.bind(mainMod .. " + r", hl.dsp.focus({ workspace = "4" }))
      hl.bind(mainMod .. " + t", hl.dsp.focus({ workspace = "5" }))
      hl.bind(mainMod .. " + y", hl.dsp.focus({ workspace = "6" }))
      hl.bind(mainMod .. " + u", hl.dsp.focus({ workspace = "7" }))
      hl.bind(mainMod .. " + i", hl.dsp.focus({ workspace = "8" }))
      hl.bind(mainMod .. " + o", hl.dsp.focus({ workspace = "9" }))
      hl.bind(mainMod .. " + p", hl.dsp.focus({ workspace = "10" }))
      hl.bind(mainMod .. " + F", hl.dsp.focus({ workspace = "previous" }))

      -- Move to workspaces
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + SHIFT + q", hl.dsp.window.move({ workspace = "1" }))
      hl.bind(mainMod .. " + SHIFT + w", hl.dsp.window.move({ workspace = "2" }))
      hl.bind(mainMod .. " + SHIFT + e", hl.dsp.window.move({ workspace = "3" }))
      hl.bind(mainMod .. " + SHIFT + r", hl.dsp.window.move({ workspace = "4" }))
      hl.bind(mainMod .. " + SHIFT + t", hl.dsp.window.move({ workspace = "5" }))
      hl.bind(mainMod .. " + SHIFT + y", hl.dsp.window.move({ workspace = "6" }))
      hl.bind(mainMod .. " + SHIFT + u", hl.dsp.window.move({ workspace = "7" }))
      hl.bind(mainMod .. " + SHIFT + i", hl.dsp.window.move({ workspace = "8" }))
      hl.bind(mainMod .. " + SHIFT + o", hl.dsp.window.move({ workspace = "9" }))
      hl.bind(mainMod .. " + SHIFT + p", hl.dsp.window.move({ workspace = "10" }))

      -- Screenshots
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("${flameshot} gui"))
      hl.bind(mainMod .. " + CTRL + S", hl.dsp.exec_cmd("shoot screen"))

      -- Theme toggle
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + CTRL + T", hl.dsp.exec_cmd("toggle-theme"))

      -- Notifications
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("makoctl dismiss"))
      hl.bind(mainMod .. " + ALT + D", hl.dsp.exec_cmd("makoctl mode -t mute"))
      hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("${nu} ${../rofi/rofi-notification.nu}"))

      -- Monitor focus
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + N", hl.dsp.focus({ monitor = "+1" }))
      hl.bind(mainMod .. " + SHIFT + N", hl.dsp.window.move({ monitor = "+1" }))
      hl.bind(mainMod .. " + TAB", hl.dsp.workspace.move({ monitor = "+1" }))
      -- TODO: new keymap
      -- hl.bind(mainMod .. " + P", hl.dsp.focus({ monitor = "-1" }))
      -- hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.move({ monitor = "-1" }))
      -- hl.bind(mainMod .. " + SHIFT + Period", hl.dsp.workspace.move({ monitor = "+1" }))
      -- hl.bind(mainMod .. " + SHIFT + Comma", hl.dsp.workspace.move({ monitor = "-1" }))

      -- Media keys (locked: usable from the lock screen too)
      -- ══════════════════════════════════════════════════════════════
      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("${pamixer} -i 5"), { locked = true })
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("${pamixer} -d 5"), { locked = true })
      hl.bind("XF86AudioMute", hl.dsp.exec_cmd("${pamixer} --toggle-mute"), { locked = true })
      hl.bind("XF86AudioMedia", hl.dsp.exec_cmd("${playerctl} play-pause"), { locked = true })
      hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("${playerctl} play-pause"), { locked = true })
      hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("${playerctl} previous"), { locked = true })
      hl.bind("XF86AudioNext", hl.dsp.exec_cmd("${playerctl} next"), { locked = true })
      hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("${brightnessctl} set +5%"), { locked = true })
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("${brightnessctl} set 5%-"), { locked = true })

      -- Function keys
      -- TODO: new keymap
      -- hl.bind("F2", hl.dsp.exec_cmd("${playerctl} previous"), { locked = true })
      -- hl.bind("F3", hl.dsp.exec_cmd("${playerctl} play-pause"), { locked = true })
      -- hl.bind("F4", hl.dsp.exec_cmd("${playerctl} next"), { locked = true })
      -- hl.bind("F6", hl.dsp.exec_cmd("${pamixer} -d 5"), { locked = true })
      -- hl.bind("F7", hl.dsp.exec_cmd("${pamixer} --toggle-mute"), { locked = true })
      -- hl.bind("F8", hl.dsp.exec_cmd("${pamixer} -i 5"), { locked = true })

      -- Mouse binds
      -- ══════════════════════════════════════════════════════════════
      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
    '';
  };

  # Autostart from tty-1
  # ══════════════════════════════════════════════════════════════
  programs.zsh.profileExtra = ''
    if [ -e $HOME/.nix-profile/etc/profile.d/nix.sh ]; then
      . $HOME/.nix-profile/etc/profile.d/nix.sh
    fi
    if [ -z "$WAYLAND_DISPLAY" ] && [ $(tty) = "/dev/tty1" ]; then
      exec start-hyprland
    fi
  '';

  # Desktop Portals / Extra Config
  # ══════════════════════════════════════════════════════════════
  xdg = {
    enable = true;

    portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-hyprland
        pkgs.xdg-desktop-portal-wlr
      ];
      configPackages = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-hyprland
        pkgs.xdg-desktop-portal-wlr
      ];
      config.common = {
        default = [ "hyprland" "gtk" "wlr" ];
      };
    };

    configFile = {
      "hypr/misc/nvim-input" = {
        source = ./misc/nvim-input.sh;
        executable = true;
      };
      "hypr/misc/nvim-edit" = {
        source = ./misc/nvim-edit.sh;
        executable = true;
      };
    };
  };
}
