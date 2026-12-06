#!/bin/bash

systemctl disable cw-client_reboot.timer
systemctl disable cw-client_weekly.timer

rm -f /etc/systemd/system/cw-client.service
rm -f /etc/systemd/system/cw-client_reboot.timer
rm -f /etc/systemd/system/cw-client_weekly.timer

systemctl daemon-reload
