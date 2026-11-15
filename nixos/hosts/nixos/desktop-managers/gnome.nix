{ config, pkgs, lib, ... }:

let
  gtkTheme    = "adw-gtk3-dark";
  iconTheme   = "Tela-circle-dark";
  cursorTheme = "Bibata-Modern-Ice";
  cursorSize  = 24;

  uiFont   = "Inter";
  monoFont = "JetBrainsMono Nerd Font";
in
{
  # ==========================================
  # GNOME Desktop (Wayland mặc định)
  # ==========================================

  services.desktopManager.gnome.enable = true;
  services.displayManager.gdm.enable = true;

  # Gỡ bớt app GNOME không cần thiết
  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    gnome-music
    epiphany
    geary
    totem
    yelp
  ];

  # ==========================================
  # Tiết kiệm RAM / CPU: tắt dịch vụ nền ít dùng
  # ==========================================

  services.gnome.tinysparql.enable = false;            # tracker: lập chỉ mục file
  services.gnome.localsearch.enable = false;           # tìm kiếm file nền (tốn RAM + I/O)
  services.gnome.gnome-remote-desktop.enable = false;  # chia sẻ màn hình từ xa

  # ==========================================
  # Themes, Extensions và công cụ
  # ==========================================

  environment.systemPackages = with pkgs; [
    # Theme
    adw-gtk3
    tela-circle-icon-theme   # chứa Tela-circle-dark
    bibata-cursors

    # Công cụ tùy chỉnh
    gnome-tweaks
    dconf-editor

    # Extensions
    gnomeExtensions.blur-my-shell
    gnomeExtensions.dash-to-dock
    gnomeExtensions.appindicator
    gnomeExtensions.coverflow-alt-tab                           # switcher có preview, liệt kê từng cửa sổ
    gnomeExtensions.just-perfection                             # chỉnh tốc độ animation
    gnomeExtensions.panel-date-format                           # định dạng ngày giờ trên panel
    gnomeExtensions.transparent-top-bar-adjustable-transparency # thanh trên không đen khi app phóng to
  ];

  services.udev.packages = [ pkgs.gnome-settings-daemon ];  # cho appindicator

  # ==========================================
  # Qt đồng bộ với GTK
  # ==========================================

  qt = {
    enable = true;
    platformTheme = "gnome";
    style = "adwaita-dark";
  };

  # ==========================================
  # Fonts (đa ngôn ngữ, render mịn)
  # ==========================================

  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      inter                       # UI chính: Latin, Cyrillic, Greek, tiếng Việt
      noto-fonts                  # phủ hầu hết các hệ chữ
      noto-fonts-cjk-sans         # Trung / Nhật / Hàn (sans)
      noto-fonts-cjk-serif        # Trung / Nhật / Hàn (serif)
      noto-fonts-color-emoji      # emoji màu
      nerd-fonts.jetbrains-mono   # monospace + icon cho terminal
      liberation_ttf              # tương thích Arial / Times / Courier
      dejavu_fonts                # dự phòng
    ];

    fontconfig = {
      enable = true;
      antialias = true;

      hinting = {
        enable = true;
        style = "slight";         # giữ đúng tỉ lệ chữ, không méo
        autohint = false;
      };

      subpixel = {
        rgba = "none";            # grayscale: mịn, không viền màu
        lcdfilter = "none";
      };

      defaultFonts = {
        sansSerif = [ uiFont "Noto Sans" "Noto Sans CJK SC" "Noto Sans Arabic" "Noto Sans Thai" ];
        serif     = [ "Noto Serif" "Noto Serif CJK SC" "DejaVu Serif" ];
        monospace = [ monoFont "Noto Sans Mono CJK SC" "DejaVu Sans Mono" ];
        emoji     = [ "Noto Color Emoji" ];
      };
    };
  };

  # ==========================================
  # Console TTY (màn hình đen khi boot / Ctrl+Alt+F3)
  # ==========================================

  console = {
    earlySetup = true;
    packages = [ pkgs.terminus_font ];
    font = "ter-v20n";                       # dùng "ter-v24n" nếu màn hình lớn/HiDPI
  };

  # Bộ gõ (fcitx5) được cấu hình trong configuration.nix

  # ==========================================
  # Dconf
  # ==========================================

  programs.dconf.enable = true;

  programs.dconf.profiles.user.databases = [
    {
      settings = {
        # ---------- Giao diện ----------
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          accent-color = "blue";

          gtk-theme = gtkTheme;
          icon-theme = iconTheme;
          cursor-theme = cursorTheme;
          cursor-size = lib.gvariant.mkUint32 cursorSize;

          font-name = "${uiFont} 11";
          document-font-name = "${uiFont} 11";
          monospace-font-name = "${monoFont} 11";

          font-antialiasing = "grayscale";
          font-hinting = "slight";
          text-scaling-factor = 1.0;

          enable-animations = true;
          enable-hot-corners = false;
          show-battery-percentage = true;

          # Đồng hồ (định dạng chi tiết do extension panel-date-format quyết định)
          clock-show-date = true;
          clock-show-weekday = false;   # tránh hiển thị trùng thứ với extension
          clock-show-seconds = false;
        };

        # ---------- Cửa sổ ----------
        "org/gnome/desktop/wm/preferences" = {
          button-layout = "appmenu:minimize,maximize,close";
          titlebar-font = "${uiFont} Bold 11";
        };

        # ---------- Phím tắt chuyển cửa sổ ----------
        "org/gnome/desktop/wm/keybindings" = {
          # Chuyển theo từng cửa sổ (không gom nhóm theo app)
          switch-windows = [ "<Super>Tab" "<Control>Tab" "<Alt>Tab" ];
          switch-windows-backward = [ "<Shift><Super>Tab" "<Shift><Control>Tab" "<Shift><Alt>Tab" ];

          # Bỏ kiểu chuyển theo nhóm app để không bị đè phím
          switch-applications = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
          switch-applications-backward = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
        };

        # ---------- Bàn phím ----------
        "org/gnome/desktop/input-sources" = {
          sources = [
            (lib.gvariant.mkTuple [ "xkb" "us" ])
          ];
        };

        # ---------- Chuột / Touchpad ----------
        "org/gnome/desktop/peripherals/mouse" = {
          accel-profile = "default";
          natural-scroll = false;
        };

        "org/gnome/desktop/peripherals/touchpad" = {
          tap-to-click = true;
          natural-scroll = true;
          two-finger-scrolling-enabled = true;
        };

        # ---------- Nautilus ----------
        "org/gnome/nautilus/preferences" = {
          default-folder-viewer = "list-view";
          show-create-link = true;
        };

        # ---------- GNOME Console ----------
        "org/gnome/Console" = {
          use-system-font = false;
          custom-font = "${monoFont} 12";
          font-scale = 1.0;
        };

        # ---------- Tắt lập chỉ mục tìm kiếm (đỡ tốn RAM/IO) ----------
        "org/freedesktop/tracker/miner/files" = {
          index-recursive-directories = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
          index-single-directories = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
        };

        # ---------- Mutter ----------
        "org/gnome/mutter" = {
          dynamic-workspaces = true;
          edge-tiling = true;
          workspaces-only-on-primary = true;
          experimental-features = [
            "scale-monitor-framebuffer"   # fractional scaling
            "xwayland-native-scaling"     # app X11 không bị mờ khi scale
          ];
        };

        # ---------- GNOME Shell ----------
        "org/gnome/shell" = {
          favorite-apps = [
            "org.gnome.Nautilus.desktop"
            "org.gnome.Console.desktop"
            "org.gnome.Settings.desktop"
          ];
          enabled-extensions = [
            "blur-my-shell@aunetx"
            "dash-to-dock@micxgx.gmail.com"
            "appindicatorsupport@rgcjonas.gmail.com"
            "CoverflowAltTab@palatis.blogspot.com"
            "just-perfection-desktop@just-perfection"
            "panel-date-format@keiii.github.com"
            "transparent-top-bar@ftpix.com"
          ];
        };

        # ---------- Transparent Top Bar ----------
        "org/gnome/shell/extensions/transparent-top-bar" = {
          transparency = lib.gvariant.mkInt32 0;   # 0 = trong suốt hoàn toàn
          dark-full-screen = false;                # không chuyển đen khi app phóng to
        };

        # ---------- Định dạng ngày giờ trên panel ----------
        "org/gnome/shell/extensions/panel-date-format" = {
          format = "%a, %b %d  %H:%M";   # Sun, Nov 15  23:46
        };

        # ---------- Just Perfection: animation nhanh hơn ----------
        "org/gnome/shell/extensions/just-perfection" = {
          animation = lib.gvariant.mkInt32 3;   # 1 = mặc định, 2 = nhanh, 3 = nhanh hơn, 4 = rất nhanh
        };

        # ---------- Dash to Dock (nhẹ: nền cố định, không đổi động) ----------
        "org/gnome/shell/extensions/dash-to-dock" = {
          dock-position = "BOTTOM";
          dock-fixed = false;
          intellihide = true;
          extend-height = false;
          dash-max-icon-size = lib.gvariant.mkInt32 44;
          transparency-mode = "FIXED";           # FIXED nhẹ hơn DYNAMIC
          background-opacity = 0.75;
          animation-time = 0.15;
          show-trash = false;
          show-mounts = false;
          click-action = "minimize-or-previews";
        };

        # ---------- Blur my Shell (chỉ giữ ở panel, tắt phần còn lại) ----------
        "org/gnome/shell/extensions/blur-my-shell/panel" = {
          blur = true;
          sigma = lib.gvariant.mkInt32 12;       # sigma thấp = nhẹ GPU hơn
          brightness = 0.8;
          static-blur = true;                    # blur tĩnh: đỡ tính lại mỗi frame
          override-background = false;           # để Transparent Top Bar lo phần nền
        };

        "org/gnome/shell/extensions/blur-my-shell/dash-to-dock" = {
          blur = false;
        };

        "org/gnome/shell/extensions/blur-my-shell/overview" = {
          blur = false;                          # tắt blur ở overview, giảm giật
        };

        "org/gnome/shell/extensions/blur-my-shell/applications" = {
          blur = false;                          # không blur cửa sổ app
        };

        "org/gnome/shell/extensions/blur-my-shell/lockscreen" = {
          blur = false;
        };
      };

      # Khóa phần giao diện chính
      locks = [
        "/org/gnome/desktop/interface/color-scheme"
        "/org/gnome/desktop/interface/gtk-theme"
        "/org/gnome/desktop/interface/icon-theme"
        "/org/gnome/desktop/interface/cursor-theme"
        "/org/gnome/desktop/interface/cursor-size"
      ];
    }
  ];

  # ==========================================
  # Biến môi trường
  # ==========================================

  environment.sessionVariables = {
    XCURSOR_THEME = cursorTheme;
    XCURSOR_SIZE = toString cursorSize;
    NIXOS_OZONE_WL = "1";   # Chrome, VS Code, Discord... chạy Wayland native
  };
}
