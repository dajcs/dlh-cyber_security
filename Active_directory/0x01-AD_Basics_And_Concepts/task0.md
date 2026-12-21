# Task 0. Domain Reconnaissance: Extracting Core Domain Information from Active Directory

## Objective

Every Active Directory environment exposes fundamental information through its root domain object. Your goal is to enumerate the domain and enumerate domain attributes. A flag has been hidden inside a non-standard attribute of the domain object.

## Your mission

Query the Active Directory domain object
Inspect both standard and non-standard attributes
Identify the attribute containing the hidden flag
Hint: Standard domain queries do not return all available attributes. Some fields require explicit property requests to be visible.

## Repo:

- GitHub repository: `dlh-cyber_security`
- Directory: `Active_directory/0x01-AD_Basics_And_Concepts`
- File: `0-flag.txt`


## **Solution**

## **Task 0: Domain Reconnaissance**

The hint points directly to the PowerShell Active Directory module, specifically the `Get-ADObject` cmdlet with the `-Properties *` parameter.

Since we have access to a Windows Server 2019 CMD environment, we can launch PowerShell directly from CMD and perform the enumeration.

### **Step 1. Login to the Windows Server 2019**

From kali login to the Windows Server 2019:

```bash
evil-winrm -i 192.168.56.20 -u labuser
```

initial password: `P@ssw0rd123!`




Load the Active Directory module:

```powershell
Import-Module ActiveDirectory
```

### **Step 2. Identify the current domain**

```powershell
Get-ADDomain


AllowedDNSSuffixes                 : {}
ChildDomains                       : {}
ComputersContainer                 : CN=Computers,DC=PENTESTLAB,DC=local
DeletedObjectsContainer            : CN=Deleted Objects,DC=PENTESTLAB,DC=local
DistinguishedName                  : DC=PENTESTLAB,DC=local
DNSRoot                            : PENTESTLAB.local
DomainControllersContainer         : OU=Domain Controllers,DC=PENTESTLAB,DC=local
DomainMode                         : Windows2016Domain
DomainSID                          : S-1-5-21-281050671-1125578517-3338290938
ForeignSecurityPrincipalsContainer : CN=ForeignSecurityPrincipals,DC=PENTESTLAB,DC=local
Forest                             : PENTESTLAB.local
InfrastructureMaster               : DC01.PENTESTLAB.local
LastLogonReplicationInterval       :
LinkedGroupPolicyObjects           : {cn={91698D1A-F8B9-4462-A84D-8CADB9C1894B},cn=policies,cn=system,DC=PENTESTLAB,DC=local, cn={E6B3E26A-D4B9-4D0D-A3F6-BD9693EE7009},cn=policies,cn=system,DC=PENTESTLAB,DC=local,
                                     cn={ED797C18-95CE-4AE4-A14C-973B684D0A4F},cn=policies,cn=system,DC=PENTESTLAB,DC=local, cn={41B7F25D-0AC1-4681-970C-91A924EFA2C4},cn=policies,cn=system,DC=PENTESTLAB,DC=local...}
LostAndFoundContainer              : CN=LostAndFound,DC=PENTESTLAB,DC=local
ManagedBy                          :
Name                               : PENTESTLAB
NetBIOSName                        : PENTESTLAB
ObjectClass                        : domainDNS
ObjectGUID                         : 56db690c-c6fc-4c4f-bed4-f87cd8ecbda4
ParentDomain                       :
PDCEmulator                        : DC01.PENTESTLAB.local
PublicKeyRequiredPasswordRolling   : True
QuotasContainer                    : CN=NTDS Quotas,DC=PENTESTLAB,DC=local
ReadOnlyReplicaDirectoryServers    : {}
ReplicaDirectoryServers            : {DC01.PENTESTLAB.local}
RIDMaster                          : DC01.PENTESTLAB.local
SubordinateReferences              : {DC=ForestDnsZones,DC=PENTESTLAB,DC=local, DC=DomainDnsZones,DC=PENTESTLAB,DC=local, CN=Configuration,DC=PENTESTLAB,DC=local}
SystemsContainer                   : CN=System,DC=PENTESTLAB,DC=local
UsersContainer                     : CN=Users,DC=PENTESTLAB,DC=local
```

This returns standard domain information, including:

| Attribute           | Description                    |
| ------------------- | ------------------------------ |
| `DNSRoot`           | Fully qualified domain name    |
| `DistinguishedName` | LDAP path of the domain object |
| `DomainSID`         | Domain security identifier     |
| `NetBIOSName`       | Short domain name              |
| `DomainMode`        | Domain functional level        |
| `PDCEmulator`       | PDC emulator domain controller |

Store the domain's distinguished name in a variable:

```powershell
$domainDN = (Get-ADDomain).DistinguishedName
```

Verify it:

```powershell
$domainDN
```

Output:

```powershell
$domainDN

DC=PENTESTLAB,DC=local
```

### **Step 3. Enumerate all domain object attributes**

First, run a standard query:

```powershell
Get-ADObject -Identity $domainDN


DistinguishedName      Name       ObjectClass ObjectGUID
-----------------      ----       ----------- ----------
DC=PENTESTLAB,DC=local PENTESTLAB domainDNS   56db690c-c6fc-4c4f-bed4-f87cd8ecbda4
```

This returns only a limited set of attributes.

Now request all available properties:

```powershell
Get-ADObject -Identity $domainDN -Properties * | Format-List *



adminDescription                            : PVFLAG0{D0M41N_M4PP3D_W1TH_P0W3RV13W_F0}
auditingPolicy                              : {0, 1}
CanonicalName                               : PENTESTLAB.local/
CN                                          :
Created                                     : 1/29/2026 11:37:24 AM
createTimeStamp                             : 1/29/2026 11:37:24 AM
creationTime                                : 134423771587695139
dc                                          : PENTESTLAB
Deleted                                     :
Description                                 : FLAG0{518f239e03cdf54404f6bc907997efcd60863dc920ee15aa73753ec6551e}
DisplayName                                 : FLAG0{518f239e03cdf54404f6bc907997efcd60863dc920ee15aa73753ec6551e_powerview}
DistinguishedName                           : DC=PENTESTLAB,DC=local
dSASignature                                : {1, 0, 0, 0...}
dSCorePropagationData                       : {12/31/1600 4:00:00 PM}
forceLogoff                                 : -9223372036854775808
fSMORoleOwner                               : CN=NTDS Settings,CN=DC01,CN=Servers,CN=Default-First-Site-Name,CN=Sites,CN=Configuration,DC=PENTESTLAB,DC=local
gPLink                                      : [LDAP://cn={91698D1A-F8B9-4462-A84D-8CADB9C1894B},cn=policies,cn=system,DC=PENTESTLAB,DC=local;0][LDAP://cn={E6B3E26A-D4B9-4D0D-A3F6-BD9693EE7009},cn=policies,cn=system,DC=PENTESTLAB,DC=local;0][LDAP://cn={ED797C18-95CE-4AE4-A14C-973B684D0A4F},cn=policies,cn=system,DC=PENTESTLAB,DC=local;0][LDAP://cn={41B7F25D-0AC1-4681-970C-91A924EFA2C4},cn=policies,cn=system,DC=PENTESTLAB,DC=local;0][LDAP://CN={31B2F340-016D-11D2-945F-00C04FB984F9},CN=Policies,CN=System,DC=PENTESTLAB,DC=local;0]
instanceType                                : 5
isCriticalSystemObject                      : True
LastKnownParent                             :
lockoutDuration                             : -6000000000
lockOutObservationWindow                    : -6000000000
lockoutThreshold                            : 0
masteredBy                                  : {CN=NTDS Settings,CN=DC01,CN=Servers,CN=Default-First-Site-Name,CN=Sites,CN=Configuration,DC=PENTESTLAB,DC=local}
maxPwdAge                                   : -36288000000000
minPwdAge                                   : -864000000000
minPwdLength                                : 1
Modified                                    : 12/21/2026 5:39:18 PM
modifiedCount                               : 1
modifiedCountAtLastProm                     : 0
modifyTimeStamp                             : 12/21/2026 5:39:18 PM
ms-DS-MachineAccountQuota                   : 10
msDS-AllUsersTrustQuota                     : 1000
msDS-Behavior-Version                       : 7
msDS-ExpirePasswordsOnSmartCardOnlyAccounts : True
msDS-IsDomainFor                            : {CN=NTDS Settings,CN=DC01,CN=Servers,CN=Default-First-Site-Name,CN=Sites,CN=Configuration,DC=PENTESTLAB,DC=local}
msDs-masteredBy                             : {CN=NTDS Settings,CN=DC01,CN=Servers,CN=Default-First-Site-Name,CN=Sites,CN=Configuration,DC=PENTESTLAB,DC=local}
msDS-NcType                                 : 0
msDS-PerUserTrustQuota                      : 1
msDS-PerUserTrustTombstonesQuota            : 10
Name                                        : PENTESTLAB
nextRid                                     : 1000
nTMixedDomain                               : 0
nTSecurityDescriptor                        : System.DirectoryServices.ActiveDirectorySecurity
ObjectCategory                              : CN=Domain-DNS,CN=Schema,CN=Configuration,DC=PENTESTLAB,DC=local
ObjectClass                                 : domainDNS
ObjectGUID                                  : 56db690c-c6fc-4c4f-bed4-f87cd8ecbda4
objectSid                                   : S-1-5-21-281050671-1125578517-3338290938
otherWellKnownObjects                       : {B:32:683A24E2E8164BD3AF86AC3C2CF3F981:CN=Keys,DC=PENTESTLAB,DC=local, B:32:1EB93889E40C45DF9F0C64D23BBB6237:CN=Managed Service Accounts,DC=PENTESTLAB,DC=local}
ProtectedFromAccidentalDeletion             : False
pwdHistoryLength                            : 24
pwdProperties                               : 0
rIDManagerReference                         : CN=RID Manager$,CN=System,DC=PENTESTLAB,DC=local
sDRightsEffective                           : 15
serverState                                 : 1
subRefs                                     : {DC=ForestDnsZones,DC=PENTESTLAB,DC=local, DC=DomainDnsZones,DC=PENTESTLAB,DC=local, CN=Configuration,DC=PENTESTLAB,DC=local}
systemFlags                                 : -1946157056
uASCompat                                   : 1
uSNChanged                                  : 340052
uSNCreated                                  : 4099
wellKnownObjects                            : {B:32:6227F0AF1FC2410D8E3BB10615BB5B0F:CN=NTDS Quotas,DC=PENTESTLAB,DC=local, B:32:F4BE92A4C777485E878E9421D53087DB:CN=Microsoft,CN=Program Data,DC=PENTESTLAB,DC=local,
                                              B:32:09460C08AE1E4A4EA0F64AEE7DAA1E5A:CN=Program Data,DC=PENTESTLAB,DC=local, B:32:22B70C67D56E4EFB91E9300FCA3DC1AA:CN=ForeignSecurityPrincipals,DC=PENTESTLAB,DC=local...}
whenChanged                                 : 12/21/2026 5:39:18 PM
whenCreated                                 : 1/29/2026 11:37:24 AM
PropertyNames                               : {adminDescription, auditingPolicy, CanonicalName, CN...}
AddedProperties                             : {}
RemovedProperties                           : {}
ModifiedProperties                          : {}
PropertyCount                               : 63


```

**This is the key command for Task 0.**

Microsoft's documentation confirms that `Get-ADObject` returns only a default subset of properties unless additional properties are explicitly requested.




Pay particular attention to attributes such as:

- `description`
- `comment`
- `info`
- `adminDescription`
- `adminDisplayName`
- `extensionAttribute1` through `extensionAttribute15` (if present)
- Any unfamiliar or custom attributes

### **Step 4. Search the output for the flag**

Instead of manually inspecting every attribute, filter the results:

```powershell
Get-ADObject -Identity $domainDN -Properties * |
    Format-List * | Out-String -Stream |
    Select-String -Pattern "flag|DLH|CTF"


adminDescription                            : PVFLAG0{D0M41N_M4PP3D_W1TH_P0W3RV13W_F0}
Description                                 : FLAG0{518f239e03cdf54404f6bc907997efcd60863dc920ee15aa73753ec6551e}
DisplayName                                 : FLAG0{518f239e03cdf54404f6bc907997efcd60863dc920ee15aa73753ec6551e_powerview}
systemFlags                                 : -1946157056

```



## **Understanding the underlying AD architecture**

Illustrative Active Directory hierarchy

There is an important distinction between three cmdlets:

| Cmdlet          | Purpose                                                      |
| --------------- | ------------------------------------------------------------ |
| `Get-ADRootDSE` | Directory server metadata and naming contexts                |
| `Get-ADDomain`  | Domain-level information                                     |
| `Get-ADObject`  | Direct enumeration of directory objects and their attributes |

You can also obtain the domain object's distinguished name through RootDSE:

```powershell
$domainDN = (Get-ADRootDSE).defaultNamingContext
```

This is closer to how native LDAP enumeration works.



## Task 0 Solution:

```bash
echo "FLAG0{518f239e03cdf54404f6bc907997efcd60863dc920ee15aa73753ec6551e}" > 0-flag.txt
git add .
git commit -m "0-flag.txt"
git push
```

