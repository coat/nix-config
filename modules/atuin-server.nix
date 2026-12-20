# Self-hosted Atuin sync server for sadbeast's machines
# (users/features/atuin.nix, wired up in users/sadbeast/nixos.nix). Clients
# encrypt end to end; the server stores only ciphertext. Reached by hostname
# over ZeroTier (modules/zerotier-hosts.nix), and only over ZeroTier: the LAN
# can't reach the open registration.
#
# Registration stays open so the first `atuin register` works; every other
# machine joins with `atuin login` and the same key.
{
  services.atuin = {
    enable = true;
    # Dual-stack: peers resolve crystalpalace to its ZeroTier IPv6 address.
    host = "::";
    port = 8888;
    openRegistration = true;
    database.createLocally = true;
  };

  # `zt+` is an iptables interface wildcard (ZeroTier names the interface
  # after the network id); the nftables backend would need `zt*`.
  networking.firewall.interfaces."zt+".allowedTCPPorts = [8888];
}
