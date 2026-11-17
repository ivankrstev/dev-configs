# PS4 ↔ CachyOS: Direct Ethernet, Internet Sharing & FTP

Connect a PS4 directly to a CachyOS laptop via Ethernet, optionally share the laptop's Wi-Fi internet connection, and transfer files with FileZilla and GoldHEN FTP.

> **Scope:** This example uses NetworkManager, a laptop Ethernet interface named `enp2s0`, and a PS4 with GoldHEN FTP. Adjust interface names and addresses if your setup differs.

## Network layout

```
Internet / Wi-Fi router
        |
     Wi-Fi (wlan0)
        |
   CachyOS laptop
   Ethernet: enp2s0
   IP: 10.55.55.1/24
        |
   Ethernet cable(Make sure it is CAT 5e or 6 for 1000Mb/s)
        |
       PS4
   IP: 10.55.55.2/24
   Gateway: 10.55.55.1
```

| Device / setting          | Value                         |
| ------------------------- | ----------------------------- |
| Laptop Ethernet interface | `enp2s0`                      |
| NetworkManager profile    | `PS4 Direct`                  |
| Laptop Ethernet IP        | `10.55.55.1/24`               |
| PS4 IP                    | `10.55.55.2`                  |
| Subnet mask               | `255.255.255.0`               |
| PS4 gateway               | `10.55.55.1`                  |
| PS4 primary DNS           | `10.55.55.1`                  |
| PS4 secondary DNS         | `1.1.1.1` (optional fallback) |
| GoldHEN FTP port          | `2121` (verify on PS4)        |

## 1. Prepare CachyOS (one time)

### Install NetworkManager's sharing helper

```
sudo pacman -S dnsmasq
```

Installs `dnsmasq`, which NetworkManager can use for DHCP/DNS when sharing a connection. You do **not** need to enable the system `dnsmasq.service` separately for NetworkManager's shared mode.

### Find the wired interface

```
ip -br link
```

Lists network interfaces. In this example, the laptop's wired interface is `enp2s0`.

### Create a separate connection profile

```
sudo nmcli connection add \
  type ethernet \
  ifname enp2s0 \
  con-name "PS4 Direct" \
  connection.autoconnect no \
  ipv4.method shared \
  ipv4.addresses 10.55.55.1/24 \
  ipv6.method disabled
```

Creates a persistent Ethernet profile with a fixed laptop IP and **shared** networking (NAT/DHCP/DNS). `connection.autoconnect no` keeps it from automatically replacing your usual wired profile.

> Run this **only once**. If `PS4 Direct` already exists, use it instead of creating duplicates. Check with `nmcli connection show`.

### Activate the PS4 profile

```
sudo nmcli connection up "PS4 Direct"
```

Applies the PS4 profile to the wired interface. Keep Wi-Fi connected if you want internet sharing.

### Verify laptop IP

```
ip -4 addr show enp2s0
```

Look for `inet 10.55.55.1/24`.

## 2. Set the PS4's IP manually

On the PS4, open:

**Settings → Network → Set Up Internet Connection → Use a LAN Cable → Custom**

Choose **Manual** IP settings:

|PS4 setting|Value|
|---|---|
|IP Address|`10.55.55.2`|
|Subnet Mask|`255.255.255.0`|
|Default Gateway|`10.55.55.1`|
|Primary DNS|`10.55.55.1`|
|Secondary DNS|`1.1.1.1`|
|MTU|Automatic|
|Proxy Server|Do Not Use|

A successful local FTP connection does **not** require internet access. Internet sharing requires the laptop's upstream network and forwarding/firewall rules to allow it.

## 3. Test the direct link

### Check PS4 connectivity

```
ping -c 4 10.55.55.2
```

Tests whether the PS4 responds over the local Ethernet connection. The PS4 may not always answer ICMP; FTP testing is the more definitive check.

### Check negotiated Ethernet speed

```
sudo ethtool enp2s0 | grep Speed
```

Reports the link speed, e.g. `100Mb/s` or `1000Mb/s`. This is **not** the actual FileZilla transfer rate. For Gigabit, both Ethernet adapters and the cable must support it.

### Check that GoldHEN FTP is reachable

On the PS4, load GoldHEN and enable its **FTP Server** under server settings. Check the port shown there (commonly `2121`). Then run:

```
nc -vz 10.55.55.2 2121
```

Checks whether the FTP TCP port accepts a connection.

## 4. Connect with FileZilla

Use **Quickconnect** or **Site Manager**:

|Field|Value|
|---|---|
|Protocol|FTP|
|Host|`10.55.55.2`|
|Port|`2121` (or your configured GoldHEN port)|
|Username|Leave empty, unless your FTP server specifies one|
|Password|Leave empty, unless your FTP server specifies one|
|Encryption|Plain FTP (trusted local cable only)|

For package transfers, the PS4 path is often `/data/pkg/` (create the directory if necessary). Use an installer compatible with your GoldHEN setup.

## 5. Mullvad VPN considerations

### Permit LAN access

```
mullvad lan set allow
```

Enables Mullvad's LAN-access setting. Check current behavior with your Mullvad version and firewall configuration; internet **forwarding** from PS4 through the laptop may still be blocked even when local FTP works.

### Launch FileZilla outside Mullvad (optional)

```
mullvad-exclude filezilla
```

Starts FileZilla outside Mullvad's VPN tunnel. This excludes **all** FileZilla traffic, not just traffic to the PS4.

If PS4 internet sharing doesn't work, test with Mullvad disconnected to separate VPN restrictions from Ethernet configuration problems.

## 6. Switch between PS4 and normal wired Internet

### Use PS4 Ethernet profile

```
sudo nmcli connection up "PS4 Direct"
```

Activates the direct PS4 profile.

### Restore normal wired profile

```
sudo nmcli connection up "Wired connection 1"
```

Restores the existing Ethernet profile for your router (assuming it uses that name).

### Show active connections

```
nmcli connection show --active
```

Lists currently active NetworkManager profiles.

## 7. Troubleshooting

- **100 Mb/s instead of 1 Gb/s:** Check `sudo ethtool enp2s0` for `1000baseT/Full`, try a known-good Cat5e/Cat6 cable, and inspect Ethernet connectors and adapters.
- **FTP timeout:** Verify `PS4 Direct` is active, the PS4 uses `10.55.55.2`, GoldHEN FTP is enabled, and Mullvad/firewall rules allow LAN connections.
- **FTP connection refused:** The PS4 is reachable, but nothing is accepting FTP on the specified port. Verify the GoldHEN FTP port/server.
- **FTP works, internet fails:** Verify Wi-Fi is connected and `ipv4.method shared` is configured. Test with Mullvad disconnected to check forwarding restrictions.
- **Duplicate profiles:** Run `nmcli -f NAME,UUID,DEVICE connection show` and remove only unwanted entries by UUID. Keep your normal wired profile.

## Quick reference

|Task|Command|
|---|---|
|Connect to PS4|`sudo nmcli connection up "PS4 Direct"`|
|Return to router|`sudo nmcli connection up "Wired connection 1"`|
|Check laptop IP|`ip -4 addr show enp2s0`|
|Ping PS4|`ping -c 4 10.55.55.2`|
|Check link speed|`sudo ethtool enp2s0 \| grep Speed`|
|Test FTP port|`nc -vz 10.55.55.2 2121`|
|Allow Mullvad LAN|`mullvad lan set allow`|
|Launch FileZilla without VPN|`mullvad-exclude filezilla`|
|List active connections|`nmcli connection show --active`|

To pick up a draggable item, press the space bar. While dragging, use the arrow keys to move the item. Press space again to drop the item in its new position, or press escape to cancel.

To pick up a draggable item, press the space bar. While dragging, use the arrow keys to move the item. Press space again to drop the item in its new position, or press escape to cancel.