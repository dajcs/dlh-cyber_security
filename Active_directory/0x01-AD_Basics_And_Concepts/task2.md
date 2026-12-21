# Task 2. Group Metadata Inspection: Uncovering Hidden Data in Active Directory Group Attributes

**Objective**:

Active Directory groups store more than just member lists. Non-standard attributes can contain legacy notes or sensitive data invisible in default queries.

**Your mission**:

Enumerate security groups in the domain Inspect non-standard attributes (such as administrative or informational fields) Identify the group containing a hidden flag

**Hint**: The target is a well-known privileged group. Default enumeration will not reveal everything some attributes must be requested explicitly.

**Repo:**

- GitHub repository: `dlh-cyber_security`
- Directory: `Active_directory/0x01-AD_Basics_And_Concepts`
- File: `2-flag.txt`


## **Solution**:

## **Task 2. Group Metadata Inspection**

Following the same methodology as Tasks 0 and 1, we will now use `Get-ADGroup` to enumerate Active Directory group objects and inspect their extended attributes.

The hint suggests a well-known privileged group, most likely `Domain Admins`, `Enterprise Admins`, or `Administrators`.

### **Step 1. Enumerate security groups**

```powershell
Get-ADGroup -Filter 'GroupCategory -eq "Security"' |
    Select-Object Name, SamAccountName, GroupScope |
    Format-Table -AutoSize


Name                                    SamAccountName                           GroupScope
----                                    --------------                           ----------
Domain Computers                        Domain Computers                             Global
Domain Controllers                      Domain Controllers                           Global
Domain Admins                           Domain Admins                                Global
Domain Users                            Domain Users                                 Global
Domain Guests                           Domain Guests                                Global
Group Policy Creator Owners             Group Policy Creator Owners                  Global
Read-only Domain Controllers            Read-only Domain Controllers                 Global
Cloneable Domain Controllers            Cloneable Domain Controllers                 Global
Protected Users                         Protected Users                              Global
Key Admins                              Key Admins                                   Global
DnsUpdateProxy                          DnsUpdateProxy                               Global
IT-Admins                               IT-Admins                                    Global
IT-Support                              IT-Support                                   Global
Service-Accounts-Group                  Service-Accounts-Group                       Global
HR-Team                                 HR-Team                                      Global
HR-Managers                             HR-Managers                                  Global
Finance-Team                            Finance-Team                                 Global
Finance-Executives                      Finance-Executives                           Global
Sales-Team                              Sales-Team                                   Global
Sales-Managers                          Sales-Managers                               Global
VPN_Users                               VPN_Users                                    Global
IT_Admins                               IT_Admins                                    Global
HR_Staff                                HR_Staff                                     Global
LDAP-Lab-Users                          LDAP-Lab-Users                               Global
PKI-Enrollers                           PKI-Enrollers                                Global
Machine-Abuse                           Machine-Abuse                                Global
Lab-ReadOnly                            Lab-ReadOnly                                 Global
Finance-Audit                           Finance-Audit                                Global
App-Admins                              App-Admins                                   Global
BH-Lab-Users                            BH-Lab-Users                                 Global
BH-IT-Admins                            BH-IT-Admins                                 Global
BH-Tier1-Servers                        BH-Tier1-Servers                             Global
BH-Replication                          BH-Replication                               Global
PV-Lab-Users                            PV-Lab-Users                                 Global
PV-IT-Admins                            PV-IT-Admins                                 Global
PV-HelpDesk                             PV-HelpDesk                                  Global
PrivilegedOps                           PrivilegedOps                                Global
PV-OpsTeam                              PV-OpsTeam                                   Global
Cert Publishers                         Cert Publishers                         DomainLocal
RAS and IAS Servers                     RAS and IAS Servers                     DomainLocal
Allowed RODC Password Replication Group Allowed RODC Password Replication Group DomainLocal
Denied RODC Password Replication Group  Denied RODC Password Replication Group  DomainLocal
DnsAdmins                               DnsAdmins                               DomainLocal
File_Admins                             File_Admins                             DomainLocal
Relay-Targets                           Relay-Targets                           DomainLocal
BH-Remote-Access                        BH-Remote-Access                        DomainLocal
Administrators                          Administrators                          DomainLocal
Users                                   Users                                   DomainLocal
Guests                                  Guests                                  DomainLocal
Print Operators                         Print Operators                         DomainLocal
Backup Operators                        Backup Operators                        DomainLocal
Replicator                              Replicator                              DomainLocal
Remote Desktop Users                    Remote Desktop Users                    DomainLocal
Network Configuration Operators         Network Configuration Operators         DomainLocal
Performance Monitor Users               Performance Monitor Users               DomainLocal
Performance Log Users                   Performance Log Users                   DomainLocal
Distributed COM Users                   Distributed COM Users                   DomainLocal
IIS_IUSRS                               IIS_IUSRS                               DomainLocal
Cryptographic Operators                 Cryptographic Operators                 DomainLocal
Event Log Readers                       Event Log Readers                       DomainLocal
Certificate Service DCOM Access         Certificate Service DCOM Access         DomainLocal
RDS Remote Access Servers               RDS Remote Access Servers               DomainLocal
RDS Endpoint Servers                    RDS Endpoint Servers                    DomainLocal
RDS Management Servers                  RDS Management Servers                  DomainLocal
Hyper-V Administrators                  Hyper-V Administrators                  DomainLocal
Access Control Assistance Operators     Access Control Assistance Operators     DomainLocal
Remote Management Users                 Remote Management Users                 DomainLocal
Storage Replica Administrators          Storage Replica Administrators          DomainLocal
Server Operators                        Server Operators                        DomainLocal
Account Operators                       Account Operators                       DomainLocal
Pre-Windows 2000 Compatible Access      Pre-Windows 2000 Compatible Access      DomainLocal
Incoming Forest Trust Builders          Incoming Forest Trust Builders          DomainLocal
Windows Authorization Access Group      Windows Authorization Access Group      DomainLocal
Terminal Server License Servers         Terminal Server License Servers         DomainLocal
Schema Admins                           Schema Admins                             Universal
Enterprise Admins                       Enterprise Admins                         Universal
Enterprise Read-only Domain Controllers Enterprise Read-only Domain Controllers   Universal
Enterprise Key Admins                   Enterprise Key Admins                     Universal
Backup_Ops                              Backup_Ops                                Universal

```

This filters out distribution groups and returns only security groups.

### **Step 2. Inspect a privileged group's extended attributes**

Start with `Domain Admins`:

```powershell
Get-ADGroup -Identity "Domain Admins" -Properties * |
    Format-List *


adminCount                      : 1
CanonicalName                   : PENTESTLAB.local/Users/Domain Admins
CN                              : Domain Admins
Created                         : 1/29/2026 11:38:13 AM
createTimeStamp                 : 1/29/2026 11:38:13 AM
Deleted                         :
Description                     :
DisplayName                     :
DistinguishedName               : CN=Domain Admins,CN=Users,DC=PENTESTLAB,DC=local
dSCorePropagationData           : {4/23/2026 8:51:06 AM, 4/23/2026 1:50:36 PM, 4/23/2026 4:52:05 AM, 2/18/2026 6:05:40 AM...}
GroupCategory                   : Security
GroupScope                      : Global
groupType                       : -2147483646
HomePage                        :
info                            : FLAG2{5b71afb34d4d0173498aa18c78cece76b07c58b05c8cbd54252050cf7421}
instanceType                    : 4
isCriticalSystemObject          : True
isDeleted                       :
LastKnownParent                 :
ManagedBy                       :
member                          : {CN=labuser,CN=Users,DC=PENTESTLAB,DC=local, CN=App-Admins,CN=Users,DC=PENTESTLAB,DC=local, CN=IT_Admins,DC=PENTESTLAB,DC=local, CN=Alice Martin,OU=Lab_Users,DC=PENTESTLAB,DC=local...}
MemberOf                        : {CN=Denied RODC Password Replication Group,CN=Users,DC=PENTESTLAB,DC=local, CN=Administrators,CN=Builtin,DC=PENTESTLAB,DC=local}
Members                         : {CN=labuser,CN=Users,DC=PENTESTLAB,DC=local, CN=App-Admins,CN=Users,DC=PENTESTLAB,DC=local, CN=IT_Admins,DC=PENTESTLAB,DC=local, CN=Alice Martin,OU=Lab_Users,DC=PENTESTLAB,DC=local...}
Modified                        : 5/13/2026 7:45:32 AM
modifyTimeStamp                 : 5/13/2026 7:45:32 AM
Name                            : Domain Admins
nTSecurityDescriptor            : System.DirectoryServices.ActiveDirectorySecurity
ObjectCategory                  : CN=Group,CN=Schema,CN=Configuration,DC=PENTESTLAB,DC=local
ObjectClass                     : group
ObjectGUID                      : 36767eb6-108c-451b-a362-0e0a3455bd8c
objectSid                       : S-1-5-21-281050671-1125578517-3338290938-512
ProtectedFromAccidentalDeletion : False
SamAccountName                  : Domain Admins
sAMAccountType                  : 268435456
sDRightsEffective               : 15
SID                             : S-1-5-21-281050671-1125578517-3338290938-512
SIDHistory                      : {}
uSNChanged                      : 336026
uSNCreated                      : 12345
whenChanged                     : 5/13/2026 7:45:32 AM
whenCreated                     : 1/29/2026 11:38:13 AM
PropertyNames                   : {adminCount, CanonicalName, CN, Created...}
AddedProperties                 : {}
RemovedProperties               : {}
ModifiedProperties              : {}
PropertyCount                   : 41

```

Pay particular attention to the following attributes:

| Attribute                | Purpose                     |
| ------------------------ | --------------------------- |
| `Description`            | Group description           |
| `adminDescription`       | Administrative description  |
| `adminDisplayName`       | Administrative display name |
| `info`                   | Additional notes            |
| `DisplayName`            | Group display name          |
| `comment`                | Additional comments         |
| `extensionAttribute1-15` | Optional extended metadata  |

### **Step 3. Search all security groups for the flag**

We can automate the enumeration using the same approach as Task 1.

```powershell
Get-ADGroup -Filter 'GroupCategory -eq "Security"' -Properties * |
    ForEach-Object {
        Write-Host "`nGroup: $($_.SamAccountName)" -ForegroundColor Cyan
        $_ | Format-List * | Out-String -Stream |
            Select-String -Pattern "FLAG2|PVFLAG2"
    }
```

Alternatively, the following command is cleaner because it only displays groups containing matching flags:

```powershell
Get-ADGroup -Filter 'GroupCategory -eq "Security"' -Properties * |
    ForEach-Object {
        $match = $_ | Format-List * | Out-String -Stream |
            Select-String -Pattern "FLAG2|PVFLAG2"

        if ($match) {
            Write-Host "`nGroup: $($_.SamAccountName)" -ForegroundColor Cyan
            $match
        }
    }


Group: Domain Admins

info                            : FLAG2{5b71afb34d4d0173498aa18c78cece76b07c58b05c8cbd54252050cf7421}

```


### **Step 4. Extract the flag**

```bash
echo "FLAG2{5b71afb34d4d0173498aa18c78cece76b07c58b05c8cbd54252050cf7421}" > 2-flag.txt
git add .
git commit -m "2-flag.txt"
git push
```

