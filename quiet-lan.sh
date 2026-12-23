#!/bin/sh
# Quiet LAN: turn an OpenWrt router into a separate network for hi-fi streaming.
# Use it as the first-boot script in the OpenWrt Firmware Selector, or run it on the router and reboot.

# Settings
WIFI_NAME=""            # Leave empty to keep Wi-Fi off.
WIFI_PASSWORD=""        # 8 to 63 characters.
WIFI_COUNTRY="TH"       # Two-letter code of your country.
ROUTER_ADDRESS="10.77.0.1/24"
LIMIT_PORTS_TO_100M=no  # yes = ports offer 100 Mbps full duplex only.
LEDS_OFF=yes            # yes = lights go dark 30 s after boot.

fail() {
	logger -s -t quiet-lan "$1"
	exit 1
}

sections_of_type() {
	uci -q show "$1" | sed -n "s/^$1\.\([^.=]*\)=$2\$/\1/p"
}

# Reuse an existing device section: some boards keep the port MAC address there.
device_section() {
	for section in $(sections_of_type network device); do
		[ "$(uci -q get "network.$section.name")" = "$1" ] && echo "$section" && return
	done
	section=$(uci add network device)
	uci set "network.$section.name=$1"
	echo "$section"
}

lan_device=$(uci -q get network.lan.device)
wan_device=$(uci -q get network.wan.device)
[ -n "$lan_device" ] && [ -n "$wan_device" ] || fail "This router needs a LAN port and a WAN port. Nothing changed."
if [ -n "$WIFI_NAME" ]; then
	[ ${#WIFI_PASSWORD} -ge 8 ] && [ ${#WIFI_PASSWORD} -le 63 ] || fail "WIFI_PASSWORD must have 8 to 63 characters. Nothing changed."
fi

uci -q delete network.lan.ipaddr
uci -q delete network.lan.netmask
uci add_list network.lan.ipaddr="$ROUTER_ADDRESS"

# IPv4 only. The default firewall already blocks new connections from WAN to LAN.
uci -q delete network.wan6
uci -q delete network.globals.ula_prefix
uci -q delete network.lan.ip6assign
uci -q delete dhcp.lan.ra
uci -q delete dhcp.lan.dhcpv6
for device in "$lan_device" "$wan_device"; do
	section=$(device_section "$device")
	uci set "network.$section.ipv6=0"
done

lan_ports=$(uci -q get "network.$(device_section "$lan_device").ports")
for port in $wan_device ${lan_ports:-$lan_device}; do
	section=$(device_section "$port")
	uci -q delete "network.$section.speed"
	uci -q delete "network.$section.duplex"
	if [ "$LIMIT_PORTS_TO_100M" = yes ]; then
		uci set "network.$section.speed=100"
		uci set "network.$section.duplex=1"
	fi
done

if [ -n "$WIFI_NAME" ]; then
	for radio in $(sections_of_type wireless wifi-device); do
		uci set "wireless.$radio.country=$WIFI_COUNTRY"
		uci set "wireless.$radio.disabled=0"
	done
	for network in $(sections_of_type wireless wifi-iface); do
		uci set "wireless.$network.ssid=$WIFI_NAME"
		uci set "wireless.$network.key=$WIFI_PASSWORD"
		radio=$(uci -q get "wireless.$network.device")
		if [ "$(uci -q get "wireless.$radio.band")" = 6g ]; then
			# 6 GHz accepts WPA3 only.
			uci set "wireless.$network.encryption=sae"
			uci set "wireless.$network.ieee80211w=2"
		else
			uci set "wireless.$network.encryption=psk2"
			uci -q delete "wireless.$network.ieee80211w"
		fi
		uci set "wireless.$network.disabled=0"
	done
fi

uci set system.@system[0].hostname=quiet-lan
uci commit

cat > /etc/init.d/quiet-lan-leds <<'EOF'
#!/bin/sh /etc/rc.common
START=99

start() {
	(
		sleep 30
		for led in /sys/class/leds/*; do
			[ -e "$led/trigger" ] || continue
			echo none > "$led/trigger"
			echo 0 > "$led/brightness"
		done
	) &
}
EOF
chmod 0755 /etc/init.d/quiet-lan-leds
if [ "$LEDS_OFF" = yes ]; then
	/etc/init.d/quiet-lan-leds enable
else
	/etc/init.d/quiet-lan-leds disable
fi

exit 0
