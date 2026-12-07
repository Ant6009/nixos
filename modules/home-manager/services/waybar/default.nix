{config, ...}: let
  palette = import ../../theme/palette.nix;
  p = palette.for config.rocinante.palette;
in {
  # Install and configure waybar via home-manager module
  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        exclusive = true;
        passthrough = false;
        fixed-center = true;
        ipc = true;
        margin-top = 3;
        margin-left = 4;
        margin-right = 4;

        modules-left = [
          "custom/ship"
          "custom/power"
          "hyprland/workspaces"
          "cpu"
          "temperature"
          "memory"
          "backlight"
        ];

        modules-center = [
          "clock"
          "custom/strata"
          "custom/strata-decode"
          "custom/strata-prefill"
          "custom/strata-gpu"
          "custom/strata-power"
        ];

        modules-right = [
          "custom/recorder"
          #  "hyprland/language"
          "tray"
          "bluetooth"
          "pulseaudio"
          "pulseaudio#microphone"
          "battery"
        ];

        backlight = {
          interval = 2;
          align = 0;
          rotate = 0;
          format = "{icon} {percent}%";
          format-icons = ["󰃞" "󰃟" "󰃝" "󰃠"];
          icon-size = 10;
          on-scroll-up = "brightnessctl set +5%";
          on-scroll-down = "brightnessctl set 5%-";
          smooth-scrolling-threshold = 1;
        };

        battery = {
          interval = 60;
          align = 0;
          rotate = 0;
          full-at = 100;
          design-capacity = false;
          states = {
            good = 95;
            warning = 30;
            critical = 20;
          };
          format = "<big>{icon}</big>  {capacity}%";
          format-charging = " {capacity}%";
          format-plugged = " {capacity}%";
          format-full = "{icon} Full";
          format-alt = "{icon} {time}";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
          ];
          format-time = "{H}h {M}min";
          tooltip = true;
          tooltip-format = "{timeTo} {power}w";
        };

        bluetooth = {
          format = "";
          format-connected = " {num_connections}";
          tooltip-format = " {device_alias}";
          tooltip-format-connected = "{device_enumerate}";
          tooltip-format-enumerate-connected = "Name: {device_alias}\nBattery: {device_battery_percentage}%";
          on-click = "blueman-manager";
        };

        clock = {
          format = "{:%H:%M}";
          format-alt = " {:%H:%M   %Y, %d %B, %A}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<span color='#${p.primary}'><b>{}</b></span>";
              days = "<span color='#${p.light}'><b>{}</b></span>";
              weeks = "<span color='#${p.green}'><b>W{}</b></span>";
              weekdays = "<span color='#${p.amber}'><b>{}</b></span>";
              today = "<span color='#${p.alert}'><b><u>{}</u></b></span>";
            };
          };
        };

        cpu = {
          format = "󰍛 {usage}%";
          interval = 1;
        };

        "hyprland/language" = {
          format = "{short}";
        };

        "hyprland/workspaces" = {
          all-outputs = true;
          format = "{name}";
          on-click = "activate";
          show-special = false;
          sort-by-number = true;
        };

        memory = {
          interval = 10;
          format = "󰾆 {used:0.1f}G";
          format-alt = "󰾆 {percentage}%";
          format-alt-click = "click";
          tooltip = true;
          tooltip-format = "{used:0.1f}GB/{total:0.1f}G";
          on-click-right = "foot --title btop sh -c 'btop'";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "";
          format-icons = {
            default = [
              ""
              ""
              " "
            ];
          };
          on-click = "pavucontrol";
          on-scroll-up = "pamixer -i 5";
          on-scroll-down = "pamixer -d 5";
          scroll-step = 5;
          on-click-right = "pamixer -t";
          smooth-scrolling-threshold = 1;
          ignored-sinks = ["Easy Effects Sink"];
        };

        "pulseaudio#microphone" = {
          format = "{format_source}";
          format-source = " {volume}%";
          format-source-muted = "";
          on-click = "pavucontrol";
          on-click-right = "pamixer --default-source -t";
          on-scroll-up = "pamixer --default-source -i 5";
          on-scroll-down = "pamixer --default-source -d 5";
        };

        temperature = {
          interval = 10;
          tooltip = false;
          hwmon-path-abs = [
            "/sys/devices/platform/coretemp.0/hwmon"
            "/sys/devices/platform/k10temp/hwmon"
          ];
          input-filename = "temp1_input";
          critical-threshold = 82;
          format-critical = "{icon} {temperatureC}°C";
          format = "󰈸 {temperatureC}°C";
        };

        tray = {
          spacing = 20;
        };

        "custom/notification" = {
          tooltip = false;
          format = "{icon}";
          format-icons = {
            notification = "<span foreground='red'><sup></sup></span>";
            none = "";
            dnd-notification = "<span foreground='red'><sup></sup></span>";
            dnd-none = "";
            inhibited-notification = "<span foreground='red'><sup></sup></span>";
            inhibited-none = "";
            dnd-inhibited-notification = "<span foreground='red'><sup></sup></span>";
            dnd-inhibited-none = "";
          };
          return-type = "json";
          exec-if = "which swaync-client";
          exec = "swaync-client -swb";
          on-click = "swaync-client -t -sw";
          on-click-right = "swaync-client -d -sw";
          escape = true;
        };

        "custom/recorder" = {
          format = "";
          tooltip = false;
          return-type = "json";
          exec = "echo '{\"class\": \"recording\"}'";
          exec-if = "pgrep wf-recorder";
          interval = 1;
          on-click = "screen-recorder";
        };

        "custom/ship" = {
          format = "{}";
          exec = "hostname | tr a-z A-Z";
          interval = "once";
          tooltip = false;
        };

        # donnager's inference server, fed by ~/.local/bin/strata-metrics
        # (Maya 8080 first, Strata 8081 fallback; one shared state per 2s).
        # When no engine answers, the script returns empty text and Waybar hides these modules.
        "custom/strata" = {
          exec = "${config.home.homeDirectory}/.local/bin/strata-metrics identity";
          interval = 2;
          return-type = "json";
          hide-empty-text = true;
          tooltip = false;
        };

        "custom/strata-decode" = {
          exec = "${config.home.homeDirectory}/.local/bin/strata-metrics decode";
          interval = 2;
          return-type = "json";
          hide-empty-text = true;
        };

        "custom/strata-prefill" = {
          exec = "${config.home.homeDirectory}/.local/bin/strata-metrics prefill";
          interval = 2;
          return-type = "json";
          hide-empty-text = true;
        };

        "custom/strata-gpu" = {
          exec = "${config.home.homeDirectory}/.local/bin/strata-metrics gpu";
          interval = 2;
          return-type = "json";
          hide-empty-text = true;
        };

        "custom/strata-power" = {
          exec = "${config.home.homeDirectory}/.local/bin/strata-metrics power";
          interval = 2;
          return-type = "json";
          hide-empty-text = true;
        };

        "custom/power" = {
          format = " ⏻ ";
          tooltip = false;
          on-click = "wlogout --protocol layer-shell";
        };
      };
    };
    style = palette.substitute config.rocinante.palette (builtins.readFile ./style.css);
  };
}
