#!/bin/bash

cp ./cw-client.service /etc/systemd/system/
cp ./cw-client_reboot.timer /etc/systemd/system/
cp ./cw-client_weekly.timer /etc/systemd/system/

systemctl daemon-reload

systemctl enable cw-client_reboot.timer
systemctl enable cw-client_weekly.timer
