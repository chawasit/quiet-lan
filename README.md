# Quiet LAN

[ภาษาไทย](README.th.md)

A free script that turns an OpenWrt router into a separate network for your streamer, music server and control phone.

It gives your hi-fi its own addresses and keeps household broadcast and discovery traffic out. You keep your home router and its settings. The script is one readable file under the MIT license.

**It will not change the sound of a working system.** A streamer buffers the music data, and the router passes that data on unchanged. Use this for a tidy, separate network, or to stop a busy home network from bothering a streamer.

## What it does

- Makes a separate audio network at `10.77.0.x`.
- Blocks new connections from the home network to the audio network.
- Lets your streamer reach the internet for streaming services.
- Turns off IPv6 on the router.
- Turns off the router lights 30 seconds after start, where OpenWrt can control them.
- Optional: limits the network ports to 100 Mbps.
- Optional: sets up Wi-Fi on the audio network, so a router with Wi-Fi needs no separate access point.

## What you need

A router that OpenWrt supports, with a WAN port and at least one LAN port. An old router may be enough. Check your exact model and hardware version in the [OpenWrt Table of Hardware](https://openwrt.org/toh/start), and read its install page before you buy or flash.

**A wrong flash can make a router unusable.** Back up the original firmware first if the install page explains how.

TP-Link ER605 v2: many units with newer TP-Link firmware cannot install OpenWrt. Read [this report](https://github.com/chill1Penguin/er605v2_openwrt_install/issues/30) first.

## Install on a new router

1. Open the [OpenWrt Firmware Selector](https://firmware-selector.openwrt.org) and select your router.
2. Open "Customize installed packages and/or first boot script".
3. Paste all of [`quiet-lan.sh`](quiet-lan.sh) into the first-boot script box. **Leave the Wi-Fi name and password empty.** This page sends the script to a public build server.
4. Select "Request build" and download the image that your router's install page names.
5. Follow the install page. If the router already runs OpenWrt, do not keep the old settings.

## Install on a router that already runs OpenWrt

This changes the router address. If you set a Wi-Fi name, it also replaces the name and password of every Wi-Fi network on the router. Make a backup in LuCI first.

1. Edit the settings at the top of `quiet-lan.sh`. You can set the Wi-Fi name and password here.
2. Copy the file to the router: `scp -O quiet-lan.sh root@192.168.1.1:/tmp/`
3. Run it: `ssh root@192.168.1.1 "sh /tmp/quiet-lan.sh && reboot"`

## Connect

1. Connect the router's WAN port to a LAN port on your home router.
2. Connect the streamer and music server to the LAN ports.
3. Open `http://10.77.0.1` from the audio network and **set a router password**.
4. For Wi-Fi, open Network > Wireless and set a name, a password and your country. For a router without Wi-Fi, connect an access point to a LAN port.
5. Join your phone to the audio Wi-Fi. Roon, AirPlay and similar apps find players only on the same network.

## Settings

| Setting | Default | Meaning |
|---|---|---|
| `WIFI_NAME`, `WIFI_PASSWORD` | empty | Wi-Fi stays off until you set both |
| `WIFI_COUNTRY` | `TH` | Two-letter country code for the Wi-Fi rules |
| `ROUTER_ADDRESS` | `10.77.0.1/24` | Change it if your home network uses `10.77.0.x` |
| `LIMIT_PORTS_TO_100M` | `no` | `yes` offers 100 Mbps only. This also slows file copies |
| `LEDS_OFF` | `yes` | `no` keeps the lights on |

## Undo

Reset OpenWrt from System > Backup / Flash Firmware. A router that was built with the script runs it again after a reset. To remove it fully, flash a normal OpenWrt image without the old settings.

## Tested

2026-12-23, on emulated x86 routers with OpenWrt 25.12.7 and 24.10.8. A second emulated machine acted as the streamer.

- The streamer got an address and reached the internet through the router.
- The home side could not open the router page. With the firewall opened on purpose, it could, so the check is able to fail.
- The 100 Mbps option and simulated Wi-Fi on 2.4 GHz and 6 GHz worked.
- A second run changed nothing. A short Wi-Fi password or a missing WAN port stopped the script before any change.

It was not tested on a physical router. If you try it, open an issue with your router model and the result.

## License

[MIT](LICENSE)
