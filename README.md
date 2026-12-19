# kill-switch

An nftables network kill switch for VPN and proxy clients that work in TUN mode,
with WireGuard support.

When the VPN client stops or crashes, nothing leaves the machine except:

- traffic through the tunnel interfaces you list;
- the VPN client's own traffic (recognised by its firewall mark);
- networks you allow explicitly, e.g. a corporate network behind WireGuard;
- **subnets the machine is directly connected to** (your home or office LAN,
  wherever you are), kept up to date on every routing change;
- the VPN servers themselves: endpoints you list plus the endpoints of all
  active WireGuard peers, detected automatically;
- DHCP, broadcast and multicast, so the LAN keeps working.

The rules live in a separate nftables table (`inet killswitch`) with a
`policy drop` output chain, so they do not depend on the VPN client being
alive. If the routing watcher dies, the last allowed set stays in place
(fail closed).

## Install

Packages are not enabled on install: review the configuration first.

### Arch Linux, Manjaro

```sh
make arch
sudo pacman -U dist/arch/kill-switch-*.pkg.tar.zst
```

### Debian, Ubuntu

```sh
sudo apt install build-essential debhelper
make deb
sudo apt install ../kill-switch_*_all.deb
```

### Fedora, RHEL, openSUSE (RPM)

```sh
sudo dnf install rpm-build systemd-rpm-macros make
make rpm
sudo dnf install dist/rpmbuild/RPMS/noarch/kill-switch-*.rpm
```

### From source

```sh
sudo make install
```

## Configure and enable

Edit `/etc/kill-switch/kill-switch.conf`; every option is described there.
Out of the box only local destinations are allowed, so at least the tunnel
interface of your VPN client must be set. A typical setup with a TUN client and
a corporate WireGuard network:

```sh
TUNNEL_INTERFACES="tun0 wg0"
ALLOW_NETWORKS="10.20.0.0/16 192.168.100.0/24"
```

Then:

```sh
sudo kill-switch check                     # validate the configuration
sudo systemctl enable --now kill-switch    # start now and on every boot
kill-switch status                         # what is allowed right now (as root)
```

Apply configuration changes with `sudo systemctl restart kill-switch`.

## Commands

| Command | What it does |
|---|---|
| `kill-switch start` | load the rules and fill the runtime sets |
| `kill-switch stop` | remove the rules; traffic flows freely |
| `kill-switch update` | refresh connected subnets and VPN endpoints |
| `kill-switch watch` | update on every routing change (`kill-switch-watch.service`) |
| `kill-switch status` | show whether it is active and what it allows |
| `kill-switch check` | validate the configuration without loading it |
| `kill-switch print` | print the generated nftables ruleset |

## Troubleshooting

Dropped packets are logged (rate limited) to the kernel log:

```sh
journalctl -k | grep 'kill-switch drop'
```

If the network stops working while the VPN client runs, look for its traffic
there: an unknown firewall mark or tunnel interface belongs in the
configuration. To get the network back at once: `sudo systemctl stop kill-switch`.

### TUN clients with policy routing

- Clients that steer traffic with policy routing usually put a firewall mark
  on their own connections and on the packets they send into the TUN. Without
  those marks in `ALLOW_MARKS` the client cannot reach its server. Look at
  `ip rule` while the client runs: `fwmark` values there are the candidates.
- Clients with an auto-redirect mode DNAT TCP to a loopback port while the
  packet keeps the physical output interface; `ALLOW_LOOPBACK_DNAT` covers that.

## License

MIT
