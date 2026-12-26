# RHCSA (EX200) Lab Environment — RHEL 10.3

- **Host:** Fedora workstation (`p4`), VirtualBox
- **VMs:** `servera` (192.168.56.102) & `serverb` (192.168.56.103), RHEL 10.3 Minimal Install
- **Network:** Dual adapter (NAT + Host-Only `vboxnet0`)
- **Snapshot:** `clean-base` on both VMs
- **SSH Aliases (`~/.ssh/config`):**
  - `servera` / `serverb` → `root` (for `rhcsa-lab.sh` harness)
  - `lab-a` / `lab-b` → `labbya` / `labbyb` (for solving labs with `sudo`)
- **Harness:** `~/rhcsa-labs/rhcsa-lab.sh` with topic packs (`task.txt`, `setup.sh`, `verify.sh`, `reset.sh`)
- **Workflow rule:** Keep scripts focused on RHEL 10.3 EX200 objectives; don't give solutions upfront unless asked.
- [X] users-groups-perms 20 DEC 2026
- [X] selinux-httpd 21 DEC 2026
- [X] net-firewall-incident 21 DEC 2026
- [X] net-proxy-outage 24 DEC 2026
- [X] grub-root-reset 25 DEC 2026
- [X] host-net-config 25 DEC 2026
- [X] user-admin-sim 25 DEC 2026
- [X] collab-dir-sim 25 DEC 2026
- [X] cron-schedule-sim 26 DEC 2026
