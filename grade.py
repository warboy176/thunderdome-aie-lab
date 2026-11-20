#!/usr/bin/env python3
"""THUNDERDOME — AlwaysInstallElevated Lab grader. Submit the flag once you own SYSTEM.

  python3 grade.py THD{...}     # submit the flag
  python3 grade.py              # show status

The flag is verified by SHA-256, so this file does not reveal it.
"""
import sys, hashlib, json, os

STAGE = ("aie-system",
         "Abuse AlwaysInstallElevated  ->  run an MSI as SYSTEM  ->  read the SYSTEM-only flag",
         "cc29972fe56bebe3f06838a8e841bb1b2d4c2115c62038900c8be27f25e7d659")
STATE = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".progress.json")


def load():
    try:
        return bool(json.load(open(STATE)))
    except Exception:
        return False


def save(done):
    try:
        json.dump(done, open(STATE, "w"))
    except Exception:
        pass


def main():
    done = load()
    for flag in sys.argv[1:]:
        if hashlib.sha256(flag.strip().encode()).hexdigest() == STAGE[2]:
            done = True
            print(f"[+] {flag}  CORRECT")
        else:
            print(f"[-] {flag}  not the THUNDERDOME AIE flag")
    save(done)
    print("\n=== THUNDERDOME — AlwaysInstallElevated Lab ===")
    print(f"  [{'x' if done else ' '}] {STAGE[0]:12} {STAGE[1]}")
    if done:
        print("\n  SYSTEM is yours. A single policy misconfiguration handed you the box.")
        print("  WITNESS ME.")


if __name__ == "__main__":
    main()
