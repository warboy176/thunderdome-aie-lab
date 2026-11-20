# seed-aie.ps1  —  THUNDERDOME AlwaysInstallElevated Lab seeder
# -----------------------------------------------------------------------------
# Stands up the deliberately-misconfigured privesc surface: a low-privilege user,
# the AlwaysInstallElevated policy flipped ON, and a flag only SYSTEM can read.
# IDEMPOTENT. Run on the box as Administrator (the Vagrantfile does this for you).
#
# Nothing weaponized ships or runs here. This only creates the vulnerable *target*.
# You build and run the proof MSI yourself, in your own isolated lab (see WALKTHROUGH.md).
$ErrorActionPreference = 'Stop'

$FLAG = 'THD{4lw4ys_1nst4ll_3l3v4t3d_pwn3d}'
$USER = 'j.doe'
$PW   = 'Gr1nd3r_9xQ!'

Write-Output '[*] Creating the low-privilege foothold user...'
if (-not (Get-LocalUser -Name $USER -ErrorAction SilentlyContinue)) {
  New-LocalUser -Name $USER -Password (ConvertTo-SecureString $PW -AsPlainText -Force) `
    -FullName 'Lab User' -Description 'THUNDERDOME low-priv foothold' -PasswordNeverExpires | Out-Null
}
# Standard user only. Added to Remote Management Users so you can WinRM in as them
# (a buyer can also just log in at the console / RDP).
Add-LocalGroupMember -Group 'Users' -Member $USER -ErrorAction SilentlyContinue
Add-LocalGroupMember -Group 'Remote Management Users' -Member $USER -ErrorAction SilentlyContinue

Write-Output '[*] Flipping AlwaysInstallElevated ON (the misconfiguration)...'
# HKLM half = the dangerous policy an admin pushes. Both HKLM and HKCU must be 1 for
# AIE to fire; the HKCU half is set in the default user hive so the foothold user
# inherits it on first logon (you can also set your own HKCU - you own it).
$keyHKLM = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Installer'
New-Item -Path $keyHKLM -Force | Out-Null
New-ItemProperty -Path $keyHKLM -Name 'AlwaysInstallElevated' -Value 1 -PropertyType DWord -Force | Out-Null

$defHive = 'C:\Users\Default\NTUSER.DAT'
try {
  reg load 'HKU\DEF' $defHive | Out-Null
  reg add 'HKU\DEF\SOFTWARE\Policies\Microsoft\Windows\Installer' /v AlwaysInstallElevated /t REG_DWORD /d 1 /f | Out-Null
} finally {
  [gc]::Collect(); Start-Sleep -Seconds 1
  reg unload 'HKU\DEF' 2>$null | Out-Null
}

Write-Output '[*] Planting the SYSTEM-only flag...'
New-Item -ItemType Directory -Force -Path 'C:\loot' | Out-Null
$flagFile = 'C:\loot\flag.txt'
Set-Content -Path $flagFile -Value $FLAG -Encoding Ascii -NoNewline
# Lock it to SYSTEM + Administrators only. The low-priv user cannot read it - you
# must run code as SYSTEM (via AIE) to get it.
icacls $flagFile /inheritance:r | Out-Null
icacls $flagFile /grant 'SYSTEM:R' 'Administrators:R' | Out-Null

Write-Output 'TD_AIE_SEED_DONE'
Write-Output '--- surface ---'
"user          : $USER / $PW  (standard user, Remote Management Users)"
"HKLM AIE      : " + (Get-ItemProperty $keyHKLM -Name AlwaysInstallElevated).AlwaysInstallElevated
"flag file     : $flagFile  (SYSTEM + Administrators only)"
"flag readable by $USER? : try it - you cannot, that is the point"
