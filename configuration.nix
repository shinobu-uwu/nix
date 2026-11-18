# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  pkgs,
  inputs,
  ...
}: let
  openlogi = pkgs.openlogi;
in {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix

    inputs.noctalia-greeter.nixosModules.default
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = false;
  boot.loader.timeout = 0;
  boot.loader.limine = {
    enable = true;
    biosSupport = false;
    secureBoot.enable = true;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  hardware.firmware = [pkgs.linux-firmware];

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  # Use Cloudflare DNS instead of DNS servers supplied by the network.
  networking.networkmanager.dns = "none";
  networking.useDHCP = false;
  networking.dhcpcd.enable = false;
  networking.nameservers = [
    "1.1.1.1"
    "1.0.0.1"
  ];

  # Set your time zone.
  time.timeZone = "America/Sao_Paulo";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "pt_BR.UTF-8";
      LC_IDENTIFICATION = "pt_BR.UTF-8";
      LC_MEASUREMENT = "pt_BR.UTF-8";
      LC_MONETARY = "pt_BR.UTF-8";
      LC_NAME = "pt_BR.UTF-8";
      LC_NUMERIC = "pt_BR.UTF-8";
      LC_PAPER = "pt_BR.UTF-8";
      LC_TELEPHONE = "pt_BR.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  # Configure console keymap
  console.keyMap = "us-acentos";

  environment.shells = [pkgs.nushell];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.shinobu = {
    isNormalUser = true;
    description = "shinobu";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "audio"
      "video"
      "users"
      "libvirtd"
      "kvm"
      "dialout"
    ];
    shell = pkgs.nushell;
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.permittedInsecurePackages = [
    "pnpm-10.29.2"
  ];

  environment.systemPackages = [
    pkgs.nh
    openlogi
  ];

  virtualisation = {
    docker.enable = true;
    libvirtd.enable = true;
  };
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.mtr.enable = true;
  programs.noisetorch.enable = true;
  # Generate spellcheck policies for Chromium-based browsers, including Chrome.
  programs.chromium = {
    enable = true;
    extraOpts = {
      SpellcheckEnabled = true;
      SpellcheckLanguage = [
        "en-US"
        "pt-BR"
      ];
    };
  };
  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [proton-ge-bin];
  };
  programs.gamemode.enable = true;

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = ["https://noctalia.cachix.org"];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    priority = 100;
  };

  security.rtkit.enable = true;
  security.sudo = {
    enable = true;
    extraConfig = ''
      Defaults passwd_timeout=0
    '';
  };
  services.pulseaudio = {
    enable = false;
  };
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber = {
      enable = true;
    };
  };

  programs.niri.enable = true;
  services.dbus.enable = true;
  security.polkit.enable = true;
  services.displayManager.noctalia-greeter = {
    enable = true;
    # Serialize protocol generation and compilation to avoid partial Wayland headers.
    package = inputs.noctalia-greeter.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs {
      enableParallelBuilding = false;
    };

    greeter-args = "--session niri";
    settings = {
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        package = pkgs.bibata-cursors;
      };
      keyboard = {
        layout = "us";
      };
    };
  };

  hardware.opentabletdriver.enable = true;
  hardware.uinput.enable = true;
  boot.kernelModules = ["uinput"];
  services.udev.packages = [openlogi];
  systemd.user.services.openlogi-agent = {
    description = "OpenLogi background agent";
    after = ["graphical-session.target"];
    wantedBy = ["graphical-session.target"];
    serviceConfig = {
      ExecStart = "${openlogi}/bin/openlogi-agent";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.amdgpu = {
    initrd.enable = true;
    opencl.enable = true;
  };

  systemd.packages = with pkgs; [lact];
  systemd.services.lactd.wantedBy = ["multi-user.target"];
  services.gvfs.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;
  hardware.bluetooth.settings = {
    General = {
      Experimental = true;
    };
  };
}
