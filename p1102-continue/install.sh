#!/bin/sh
# Continue button for two-sided printing. Run on the Pi: sudo sh install.sh
# Undo: sudo sh install.sh remove
set -e
cd "$(dirname "$0")"
Q=HP_LaserJet_Professional_P1102
URI='usb://HP/LaserJet%20Professional%20P1102'
if [ "$1" = remove ]; then
	lpadmin -p $Q -v "$URI"
	systemctl disable --now p1102-continue
	rm -f /etc/systemd/system/p1102-continue.service /usr/local/sbin/p1102-continue /usr/lib/cups/backend/duplex
	systemctl daemon-reload
	ufw delete allow from 192.168.1.0/24 to any port 6310 proto tcp
	echo "Removed."
	exit
fi
id p1102-continue >/dev/null 2>&1 || useradd -rM -s /usr/sbin/nologin -G lpadmin p1102-continue
install -d -m755 /var/lib/p1102-duplex
install -m700 duplex /usr/lib/cups/backend/
install -m755 p1102-continue /usr/local/sbin/
install -m644 p1102-continue.service /etc/systemd/system/
systemctl daemon-reload
systemctl enable p1102-continue
systemctl restart p1102-continue
ufw allow from 192.168.1.0/24 to any port 6310 proto tcp
lpadmin -p $Q -v "duplex:$URI"
echo "Installed: http://192.168.1.130:6310"
