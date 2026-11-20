# Build the AlwaysInstallElevated lab

Two ways; both land the same misconfigured box at 10.66.7.2.

## Option A — Vagrant (recommended)
```bash
vagrant plugin install vagrant-reload   # (only if not already present)
cd build && vagrant up
```

## Option B — your own hypervisor + the eval ISO
1. Download the Windows Server 2022 evaluation ISO from Microsoft.
2. Boot a VM from it with `iso/autounattend.xml` attached as a second CD (unattended
   install, static IP 10.66.7.2, WinRM on).
3. Run `provision/seed-aie.ps1` on the box as Administrator.

## What gets built
- `j.doe` / `Gr1nd3r_9xQ!` — a standard (non-admin) user.
- `HKLM\…\Installer\AlwaysInstallElevated = 1` — the misconfiguration.
- `C:\loot\flag.txt` — the flag, readable by SYSTEM / Administrators only.

Nothing weaponized is built or shipped here — only the vulnerable target. You build the
one-line proof MSI yourself with standard tooling (see ../WALKTHROUGH.md).

Tear down: `vagrant destroy -f` (or delete the VM).
