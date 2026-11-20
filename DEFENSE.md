# Defending against AlwaysInstallElevated

This lab teaches an attack so you can shut it down. `AlwaysInstallElevated` is a
documented Windows Installer policy (Microsoft docs: "Always install with elevated
privileges"). When it is enabled, any user who runs an `.msi` has that install execute
as `NT AUTHORITY\SYSTEM`. It is a well-known local privilege-escalation misconfiguration
- this pack exists to help learners and defenders find it and fix it.

## Why it is dangerous

The policy exists in two halves. It only takes effect when BOTH are enabled:

- `HKLM\Software\Policies\Microsoft\Windows\Installer\AlwaysInstallElevated = 1`
- `HKCU\Software\Policies\Microsoft\Windows\Installer\AlwaysInstallElevated = 1`

An admin usually sets the machine half (HKLM) to push software. But a standard user can
set their OWN user half (HKCU), and once both are 1, that user can install any MSI as
SYSTEM - a full handoff of the box. There is no safe use of this policy.

## Detection

Audit every machine for the HKLM value (the half a standard user cannot fix for you):

```powershell
# Flags any host where the machine policy is enabled
$p = "HKLM:\Software\Policies\Microsoft\Windows\Installer"
$v = (Get-ItemProperty -Path $p -Name AlwaysInstallElevated -ErrorAction SilentlyContinue).AlwaysInstallElevated
if ($v -eq 1) { "VULNERABLE: $env:COMPUTERNAME has AlwaysInstallElevated (HKLM) enabled" }
```

```cmd
reg query HKLM\Software\Policies\Microsoft\Windows\Installer /v AlwaysInstallElevated
reg query HKCU\Software\Policies\Microsoft\Windows\Installer /v AlwaysInstallElevated
```

- Standard privesc audit tools report it directly (it is a default check in every
  Windows privesc checklist), so your own blue team / vuln scans should too.
- In Group Policy it is "Always install with elevated privileges" under
  Administrative Templates > Windows Components > Windows Installer, in BOTH the
  Computer and User configuration. Inventory your GPOs for it.

## Remediation

- Set the policy to **Disabled** (or delete the value) in BOTH Computer and User
  configuration via GPO, or set each registry value to `0`:

```cmd
reg add HKLM\Software\Policies\Microsoft\Windows\Installer /v AlwaysInstallElevated /t REG_DWORD /d 0 /f
reg add HKCU\Software\Policies\Microsoft\Windows\Installer /v AlwaysInstallElevated /t REG_DWORD /d 0 /f
```

- Never enable it. Software that genuinely needs to install elevated should go through
  proper machine-scoped deployment (Group Policy software installation, Microsoft
  Intune, or SCCM/Configuration Manager) - none of which require this policy.
- Enforce least privilege: standard users should not be local administrators, and MSI
  installs by non-admins should be controlled.

## Monitoring

- Alert (SIEM/EDR) on any write to
  `...\Policies\Microsoft\Windows\Installer\AlwaysInstallElevated` in either hive.
- Alert on `msiexec` installs launched by a non-administrator that spawn child
  processes as `NT AUTHORITY\SYSTEM`.

## References

- Microsoft: "Always install with elevated privileges" Windows Installer policy.
- MITRE ATT&CK T1548.002 - Abuse Elevation Control Mechanism: Bypass User Account
  Control / elevated installer policies.

Learn the attack in `WALKTHROUGH.md`, then come back here and make sure it can never
work on a box you own.
