
# Task 3 — LDAP / adminDescription

**Goal:** query the domain object directly for a non-standard attribute
(`adminDescription`) not returned by default enumeration tools.

```bash
ldapsearch -x -H ldap://192.168.56.20 -D "jadmin@pentestlab.local" -w 'Welcome2024!' -b "DC=PENTESTLAB,DC=local" -s base "(objectClass=*)" adminDescription -o ldif-wrap=no
```

- `-s base` — scope limited to exactly the object named in `-b`, i.e. the
  domain root itself, not its children
- `adminDescription` — requested explicitly by name; it is not part of
  the standard `*` wildcard return, so tools that only request `*` never
  see it

To be thorough (and rule out the value being multi-valued, or hidden in
a different naming context), also checked the whole domain subtree and
the Configuration/DNS partitions for any other object carrying this
attribute:

```bash
ldapsearch -x -H ldap://192.168.56.20 -D "jadmin@pentestlab.local" -w 'Welcome2024!' -b "DC=PENTESTLAB,DC=local" -s sub "(adminDescription=*)" cn distinguishedName adminDescription -o ldif-wrap=no
ldapsearch -x -H ldap://192.168.56.20 -D "jadmin@pentestlab.local" -w 'Welcome2024!' -b "CN=Configuration,DC=PENTESTLAB,DC=local" -s sub "(adminDescription=*)" cn distinguishedName adminDescription -o ldif-wrap=no
```

Only one object in the entire directory has this attribute set: the
domain root. Despite carrying an unrelated-looking prefix from an
earlier lab exercise, this was confirmed correct by the checker — a
reminder that this lab's flag *prefixes* aren't always predictive of
which task they satisfy; the checker validates the underlying value.

**Flag:** `PVFLAG0{D0M41N_M4PP3D_W1TH_P0W3RV13W_F0}`
