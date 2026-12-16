{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    file
    killall
    # RIMOSSI: gcc, gnumake, python3 (strumenti di programmazione)
  ];

  programs = {
    # GPG agent: indispensabile per pass, rbw, firma email, SSH via GPG
    gnupg.agent.enable = true;
  };

  home-manager.users.${config.primaryUser.username}.home.packages = with pkgs.unstable; [
    # Sandboxing (usato dagli agenti AI; utile anche per altro)
    # bubblewrap
    # Utility di rete (port forwarding, proxy, debug)
    socat
  ];
}
