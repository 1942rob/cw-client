# CW Client - A Certwarden Client
A bash-based systemd-triggered client for [Certwarden](https://www.certwarden.com/)

## Instructions

### Installation
1. Extract files to /opt/cw-client/
2. Run `/opt/cw-client/systemd/install.sh` to setup the cw-client systemd service and timers

### Configuration
1. Create one or more config files for you certwarden certificates under `/opt/cw-client/targets.d/`  
   (Refer to `/opt/cw-client/targets.d/` for an example configuration)
2. Run `systemctl start cw-client` to do the initial certificate retrieval.

### Removal
1. Run `/opt/cw-client/systemd/uninstall.sh`
2. delete `/opt/cw-client/`
