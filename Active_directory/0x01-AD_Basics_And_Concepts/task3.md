# Task 3. Registry Investigation: Discovering Hidden Data in the Windows Registry

**Objective**:

Not all sensitive information lives inside Active Directory. Administrators sometimes store configuration data or credentials directly in the Windows registry. Your goal is to find a custom key created for this lab.

**Your mission**:

Navigate the Windows registry to find custom or non-standard keys Look for entries that do not belong to standard Windows applications Read the value stored under the custom key

**Hint**: Focus your investigation under the software section of the local machine registry hive. Look for a key that references this lab environment.

**Repo:**

- GitHub repository: `dlh-cyber_security`
- Directory: `Active_directory/0x01-AD_Basics_And_Concepts`
- File: `3-flag.txt`

## **Solution**:

## **Task 3. Registry Investigation**

Unlike the previous tasks, this flag is stored locally in the Windows Registry rather than in Active Directory.

The hint explicitly points to:

```
HKEY_LOCAL_MACHINE\SOFTWARE
```

We can investigate this using either CMD or PowerShell. Both are available natively on Windows Server 2019.

### **Step 1. Understand the registry structure**

Illustrative registry hierarchy and expected flag location:

**Windows Registry**
- HKEY_CLASSES_ROOT
- HKEY_CURRENT_USER
- **HKEY_LOCAL_MACHINE (HKLM)**
  - HARDWARE
  - SAM
  - SECURITY
  - **SOFTWARE** (Target)
    - Microsoft
    - Classes
    - WOW6432Node
    - Custom lab key
      - Hidden flag value
  - SYSTEM
- HKEY_USERS
- HKEY_CURRENT_CONFIG


### **Step 2. Enumerate registry keys**

**Using CMD:**

```cmd
reg query HKLM\SOFTWARE
```

**Using PowerShell:**

```powershell
Get-ChildItem HKLM:\SOFTWARE |
    Select-Object PSChildName
```

Look for unfamiliar keys containing names such as `Lab`, `DLH`, `CyberSecurity`, or `CTF`. These are potential names, not confirmed keys in your environment.

### **Step 3. Search for custom lab keys**

Using PowerShell:

```powershell
Get-ChildItem HKLM:\SOFTWARE |
    Where-Object {
        $_.PSChildName -match "lab|dlh|cyber|ctf|flag"
    } |
    Select-Object Name
```

### **Step 4. Search directly for the flag**

Since we already know the expected flag naming convention from previous tasks, we can use the native `reg query` command to recursively search registry value data.

```
reg query HKLM\SOFTWARE /s /f "FLAG3" /d
```

**This is the recommended command for Task 3.** It works in both CMD and PowerShell.

| Parameter       | Function                   |
| --------------- | -------------------------- |
| `HKLM\SOFTWARE` | Target registry location   |
| `/s`            | Recursively search subkeys |
| `/f "FLAG3"`    | Search pattern             |
| `/d`            | Search registry value data |

An illustrative result would look like:

```
HKEY_LOCAL_MACHINE\SOFTWARE\HolbertonLab
    Flag    REG_SZ    FLAG3{...}

End of search: 1 match(es) found.
```

### **Step 5. Read the identified registry key**

Once you discover the custom key, inspect all its values.

CMD:

```
reg query "HKLM\SOFTWARE\HolbertonLab"
```

PowerShell:

```powershell
Get-ItemProperty -Path "HKLM:\SOFTWARE\HolbertonLab"

TaskFlag     : FLAG3{921d2a56bd128240587aa7abbcad0a37fb8e5c6e091fa763754f27648fbe}
PSPath       : Microsoft.PowerShell.Core\Registry::HKEY_LOCAL_MACHINE\SOFTWARE\HolbertonLab
PSParentPath : Microsoft.PowerShell.Core\Registry::HKEY_LOCAL_MACHINE\SOFTWARE
PSChildName  : HolbertonLab
PSDrive      : HKLM
PSProvider   : Microsoft.PowerShell.Core\Registry
```



### **Step 6. Save the flag**

```bash
echo "FLAG3{921d2a56bd128240587aa7abbcad0a37fb8e5c6e091fa763754f27648fbe}" > 3-flag.txt
git add .
git commit -m "3-flag.txt"
git push
```

