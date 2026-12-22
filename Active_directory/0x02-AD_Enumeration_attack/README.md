# Active Directory — Enumeration & Credential Abuse

Target: `192.168.56.20` (DC01.PENTESTLAB.local, Windows Server 2019)
Tools: `ldapsearch`, `crackmapexec`, `impacket` suite (`GetNPUsers`, `GetUserSPNs`,
`secretsdump`), `hashcat`, `smbclient`

This module builds on credential-abuse techniques rather than pure LDAP
attribute hunting: each task recovers a new credential through a distinct
Kerberos or LDAP weakness, then uses it to reach the next one — ending in
full domain compromise via DCSync and Pass-the-Hash.

## [Task 0. AS-REP Roasting](./task0.md)
## [Task 1. Kerberoasting](./task1.md)
## [Task 2. LDAP Enumeration and BloodHound (description-field credentials)](./task2.md)
## [Task 3. LDAP / adminDescription](./task3.md)
## [Task 4. DCSync Attack](./task4.md)


---

## Key lessons

1. **AS-REP Roasting requires no credentials at all** — only a
   pre-auth-disabled account name, found through a UAC bitwise-AND LDAP
   filter, not general enumeration.
2. **Kerberoasting turns any authenticated session into a password-cracking
   opportunity** — every SPN-bearing account is a target, and weak
   service-account passwords are the norm, not the exception.
3. **Plaintext credentials in `description` fields are still one of the
   most common real-world misconfigurations** — but this lab consistently
   plants decoys alongside real ones, so every discovered credential must
   be verified by an actual authentication attempt, not assumed correct
   because it looks plausible.
4. **Non-default LDAP attributes (`adminDescription`, `comment`, etc.)
   require explicitly naming them** — the `*` wildcard does not return
   everything an object holds.
5. **DCSync is the highest-impact technique in this chain**: a single
   over-privileged low-tier account (`svc_backup`, meant only to run
   backups) turned out to hold replication rights equivalent to a domain
   controller, enabling a full domain compromise via Pass-the-Hash with
   zero code execution on the target.
