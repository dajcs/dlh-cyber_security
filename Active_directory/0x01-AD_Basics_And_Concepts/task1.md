# Task 1. Service Account Enumeration: Investigating Misconfigured Service Account Attributes

**Objective**:

Service accounts are often poorly maintained. Sensitive information is sometimes stored directly in user attributes visible to any authenticated domain user. Your goal is to find what has been left behind.

**Your mission**:

Focus on service accounts (accounts with prefixes like svc) Focus on service accounts and inspect their attributes carefully Look beyond standard properties

**Hint**: The flag is stored in an attribute that is not shown by default enumeration. You need to explicitly request extended properties to retrieve it

**Repo:**

- GitHub repository: `dlh-cyber_security`
- Directory: `Active_directory/0x01-AD_Basics_And_Concepts`
- File: `1-flag.txt`

## **Solution**:

## **Task 1. Service Account Enumeration**

This task follows the same principle as Task 0, but instead of querying the domain object with `Get-ADObject`, we will enumerate user objects with `Get-ADUser`.

The objective is to identify service accounts with names beginning with `svc` and inspect their extended LDAP attributes.

### **Step 1. Identify service accounts**

In the existing PowerShell session, execute:

```powershell
Get-ADUser -Filter 'SamAccountName -like "svc*"'



DistinguishedName : CN=SvcBackup,OU=ServiceAccts,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : SvcBackup
ObjectClass       : user
ObjectGUID        : 8485fdb2-ff5a-418a-b8ab-2b80d0a0ee86
SamAccountName    : svc.backup
SID               : S-1-5-21-281050671-1125578517-3338290938-1137
Surname           :
UserPrincipalName : svc.backup@pentestlab.local

DistinguishedName : CN=SvcWeb,OU=ServiceAccts,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : SvcWeb
ObjectClass       : user
ObjectGUID        : 636490ac-5187-4439-995b-cf9a8bd6a9c8
SamAccountName    : svc.web
SID               : S-1-5-21-281050671-1125578517-3338290938-1138
Surname           :
UserPrincipalName : svc.web@pentestlab.local

DistinguishedName : CN=Application Service,OU=IT-ServiceAccounts,OU=IT,OU=PENTESTLAB-CORP,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : Application Service
ObjectClass       : user
ObjectGUID        : 69e8ef8d-a01f-41af-8b50-fa6872eedbb8
SamAccountName    : svc_app
SID               : S-1-5-21-281050671-1125578517-3338290938-1130
Surname           :
UserPrincipalName : svc_app@PENTESTLAB.local

DistinguishedName : CN=Backup Service,OU=IT-ServiceAccounts,OU=IT,OU=PENTESTLAB-CORP,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : Backup Service
ObjectClass       : user
ObjectGUID        : b73ef25f-eb0a-43a9-b651-f51dc47cdd25
SamAccountName    : svc_backup
SID               : S-1-5-21-281050671-1125578517-3338290938-1128
Surname           :
UserPrincipalName : svc_backup@PENTESTLAB.local

DistinguishedName : CN=svc_deploy,CN=Users,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : svc_deploy
ObjectClass       : user
ObjectGUID        : 7feed2d5-90f1-4b9c-a00a-17b3fab71d63
SamAccountName    : svc_deploy
SID               : S-1-5-21-281050671-1125578517-3338290938-1198
Surname           :
UserPrincipalName : svc_deploy@pentestlab.local

DistinguishedName : CN=IIS Service,OU=IT-ServiceAccounts,OU=IT,OU=PENTESTLAB-CORP,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : IIS Service
ObjectClass       : user
ObjectGUID        : 713337a6-bd19-41a4-ad4f-d990b9808a60
SamAccountName    : svc_iis
SID               : S-1-5-21-281050671-1125578517-3338290938-1131
Surname           :
UserPrincipalName : svc_iis@PENTESTLAB.local

DistinguishedName : CN=Monitor Service,OU=BH-ServiceAccounts,OU=BH-Project,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         : Monitor
Name              : Monitor Service
ObjectClass       : user
ObjectGUID        : 594d8861-d63f-4218-b422-094666d33d0e
SamAccountName    : svc_monitor
SID               : S-1-5-21-281050671-1125578517-3338290938-1180
Surname           : Service
UserPrincipalName : svc_monitor@pentestlab.local

DistinguishedName : CN=SQL Service,OU=Service-Accounts,OU=LDAP-Project,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : SQL Service
ObjectClass       : user
ObjectGUID        : 501b41c7-d91e-45f6-b2c7-702566cb9f4d
SamAccountName    : svc_mssql
SID               : S-1-5-21-281050671-1125578517-3338290938-1152
Surname           :
UserPrincipalName : svc_mssql@pentestlab.local

DistinguishedName : CN=PKI Service,OU=Service-Accounts,OU=LDAP-Project,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         : PKI
Name              : PKI Service
ObjectClass       : user
ObjectGUID        : cebfd122-d494-4877-bd0e-734ca3cbe919
SamAccountName    : svc_pki
SID               : S-1-5-21-281050671-1125578517-3338290938-1160
Surname           : Service
UserPrincipalName : svc_pki@pentestlab.local

DistinguishedName : CN=Print Service,OU=PV-ServiceAccounts,OU=PV-Project,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         : Print
Name              : Print Service
ObjectClass       : user
ObjectGUID        : 9cd55883-650c-4f63-85ad-439cbb1b4c3c
SamAccountName    : svc_print
SID               : S-1-5-21-281050671-1125578517-3338290938-1194
Surname           : Service
UserPrincipalName : svc_print@pentestlab.local

DistinguishedName : CN=Relay Service,OU=Service-Accounts,OU=LDAP-Project,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         : Relay
Name              : Relay Service
ObjectClass       : user
ObjectGUID        : 911dbeea-8553-40f8-802e-79b4c47f89a5
SamAccountName    : svc_relay
SID               : S-1-5-21-281050671-1125578517-3338290938-1161
Surname           : Service
UserPrincipalName : svc_relay@pentestlab.local

DistinguishedName : CN=Service Reporting,CN=Users,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : Service Reporting
ObjectClass       : user
ObjectGUID        : bfc9c925-33b2-4598-8946-bc92394e97f5
SamAccountName    : svc_reporting
SID               : S-1-5-21-281050671-1125578517-3338290938-1163
Surname           :
UserPrincipalName :

DistinguishedName : CN=SQL Service Account,OU=IT-ServiceAccounts,OU=IT,OU=PENTESTLAB-CORP,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : SQL Service Account
ObjectClass       : user
ObjectGUID        : 8048c900-892e-4f0f-981d-ae92407b077b
SamAccountName    : svc_sql
SID               : S-1-5-21-281050671-1125578517-3338290938-1106
Surname           :
UserPrincipalName : svc_sql@PENTESTLAB.local

DistinguishedName : CN=SQL Service 2,OU=BH-ServiceAccounts,OU=BH-Project,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         : SQL2
Name              : SQL Service 2
ObjectClass       : user
ObjectGUID        : 32acb2bb-3a24-4091-875a-ffb0e7deb333
SamAccountName    : svc_sql2
SID               : S-1-5-21-281050671-1125578517-3338290938-1185
Surname           : Service
UserPrincipalName : svc_sql2@pentestlab.local

DistinguishedName : CN=svc_web,CN=Users,DC=PENTESTLAB,DC=local
Enabled           : True
GivenName         :
Name              : svc_web
ObjectClass       : user
ObjectGUID        : 0e47d385-75c1-4727-8c21-4cb471922341
SamAccountName    : svc_web
SID               : S-1-5-21-281050671-1125578517-3338290938-1195
Surname           :
UserPrincipalName : svc_web@pentestlab.local
```

For a cleaner overview:

```powershell
Get-ADUser -Filter 'SamAccountName -like "svc*"' |
    Select-Object Name, SamAccountName, Enabled |
    Format-Table -AutoSize


Name                SamAccountName Enabled
----                -------------- -------
SvcBackup           svc.backup        True
SvcWeb              svc.web           True
Application Service svc_app           True
Backup Service      svc_backup        True
svc_deploy          svc_deploy        True
IIS Service         svc_iis           True
Monitor Service     svc_monitor       True
SQL Service         svc_mssql         True
PKI Service         svc_pki           True
Print Service       svc_print         True
Relay Service       svc_relay         True
Service Reporting   svc_reporting     True
SQL Service Account svc_sql           True
SQL Service 2       svc_sql2          True
svc_web             svc_web           True
```

This will identify accounts whose usernames begin with `svc`, regardless of their organizational unit (OU), within the current domain.

### **Step 2. Enumerate extended attributes**

```powershell
Get-ADUser -Filter 'SamAccountName -like "svc*"' -Properties * |
    Format-List *



AccountExpirationDate                :
accountExpires                       : 9223372036854775807
AccountLockoutTime                   :
AccountNotDelegated                  : False
AllowReversiblePasswordEncryption    : False
AuthenticationPolicy                 : {}
AuthenticationPolicySilo             : {}
BadLogonCount                        : 2
badPasswordTime                      : 134219403235677607
badPwdCount                          : 2
CannotChangePassword                 : False
CanonicalName                        : PENTESTLAB.local/ServiceAccts/SvcBackup
Certificates                         : {}
City                                 :
CN                                   : SvcBackup
codePage                             : 0
Company                              :
CompoundIdentitySupported            : {}
Country                              :
countryCode                          : 0
Created                              : 4/14/2026 2:43:48 AM
createTimeStamp                      : 4/14/2026 2:43:48 AM
Deleted                              :
Department                           :
Description                          : FLAG1{747fb213581c9cd487fc6e77bf4e54aa6321839fe023b0551ceef706cbc6}
DisplayName                          :
DistinguishedName                    : CN=SvcBackup,OU=ServiceAccts,DC=PENTESTLAB,DC=local
Division                             :
DoesNotRequirePreAuth                : False
dSCorePropagationData                : {4/23/2026 8:51:06 AM, 12/31/1600 4:00:01 PM}
EmailAddress                         :
EmployeeID                           :
EmployeeNumber                       :
Enabled                              : True
Fax                                  :
GivenName                            :
HomeDirectory                        :
HomedirRequired                      : False
HomeDrive                            :
HomePage                             :
HomePhone                            :
Initials                             :
instanceType                         : 4
isDeleted                            :
KerberosEncryptionType               : {}
LastBadPasswordAttempt               : 4/29/2026 5:45:23 AM
LastKnownParent                      :
lastLogoff                           : 0
lastLogon                            : 0
LastLogonDate                        :
LockedOut                            : False
logonCount                           : 0
LogonWorkstations                    :
Manager                              :
MemberOf                             : {CN=Backup_Ops,DC=PENTESTLAB,DC=local}
MNSLogonAccount                      : False
MobilePhone                          :
Modified                             : 4/16/2026 3:14:27 AM
modifyTimeStamp                      : 4/16/2026 3:14:27 AM
msDS-User-Account-Control-Computed   : 8388608
Name                                 : SvcBackup
nTSecurityDescriptor                 : System.DirectoryServices.ActiveDirectorySecurity
ObjectCategory                       : CN=Person,CN=Schema,CN=Configuration,DC=PENTESTLAB,DC=local
ObjectClass                          : user
ObjectGUID                           : 8485fdb2-ff5a-418a-b8ab-2b80d0a0ee86
objectSid                            : S-1-5-21-281050671-1125578517-3338290938-1137
Office                               :
OfficePhone                          :
Organization                         :
OtherName                            :
PasswordExpired                      : True
PasswordLastSet                      : 4/14/2026 2:43:48 AM
PasswordNeverExpires                 : False
PasswordNotRequired                  : False
POBox                                :
PostalCode                           :
PrimaryGroup                         : CN=Domain Users,CN=Users,DC=PENTESTLAB,DC=local
primaryGroupID                       : 513
PrincipalsAllowedToDelegateToAccount : {}
ProfilePath                          :
ProtectedFromAccidentalDeletion      : False
pwdLastSet                           : 134206334283624989
SamAccountName                       : svc.backup
sAMAccountType                       : 805306368
ScriptPath                           :
sDRightsEffective                    : 15
ServicePrincipalNames                : {}
SID                                  : S-1-5-21-281050671-1125578517-3338290938-1137
SIDHistory                           : {}
SmartcardLogonRequired               : False
State                                :
StreetAddress                        :
Surname                              :
Title                                : Service
TrustedForDelegation                 : False
TrustedToAuthForDelegation           : False
UseDESKeyOnly                        : False
userAccountControl                   : 512
userCertificate                      : {}
UserPrincipalName                    : svc.backup@pentestlab.local
uSNChanged                           : 278762
uSNCreated                           : 266356
whenChanged                          : 4/16/2026 3:14:27 AM
whenCreated                          : 4/14/2026 2:43:48 AM
PropertyNames                        : {AccountExpirationDate, accountExpires, AccountLockoutTime, AccountNotDelegated...}
AddedProperties                      : {}
RemovedProperties                    : {}
ModifiedProperties                   : {}
PropertyCount                        : 104

AccountExpirationDate                :
accountExpires                       : 9223372036854775807
AccountLockoutTime                   :
AccountNotDelegated                  : False
AllowReversiblePasswordEncryption    : False
AuthenticationPolicy                 : {}
AuthenticationPolicySilo             : {}
BadLogonCount                        : 2
badPasswordTime                      : 134219403235677607
badPwdCount                          : 2
CannotChangePassword                 : False
CanonicalName                        : PENTESTLAB.local/ServiceAccts/SvcWeb
Certificates                         : {}
City                                 :
CN                                   : SvcWeb
codePage                             : 0
Company                              :
CompoundIdentitySupported            : {}
Country                              :
countryCode                          : 0
Created                              : 4/14/2026 2:43:48 AM
createTimeStamp                      : 4/14/2026 2:43:48 AM
Deleted                              :
Department                           :
Description                          :
DisplayName                          :

. . .

```

The `-Properties *` parameter retrieves all populated, accessible attributes rather than just the default subset.




Potential attributes of interest:

| Attribute                | Intended purpose           |
| ------------------------ | -------------------------- |
| `Description`            | Account description        |
| `info`                   | Administrative notes       |
| `comment`                | Account comments           |
| `adminDescription`       | Administrative description |
| `DisplayName`            | Account display name       |
| `extensionAttribute1-15` | Optional extended metadata |
| `employeeID`             | Employee identifier        |

### **Step 3. Filter the output for flags**

Based on the flag format we discovered in Task 0, run:

```powershell
Get-ADUser -Filter 'SamAccountName -like "svc*"' -Properties * |
    Format-List * | Out-String -Stream |
    Select-String -Pattern "FLAG1|PVFLAG1"


Description                          : FLAG1{747fb213581c9cd487fc6e77bf4e54aa6321839fe023b0551ceef706cbc6}

```

However, this does not necessarily tell you which service account owns the attribute.

The following version preserves the account name.

```powershell
Get-ADUser -Filter 'SamAccountName -like "svc*"' -Properties * |
    ForEach-Object {
        Write-Host "`nAccount: $($_.SamAccountName)" -ForegroundColor Cyan
        $_ | Format-List * | Out-String -Stream |
            Select-String -Pattern "FLAG1|PVFLAG1"
    }


Account: svc.backup

Description                          : FLAG1{747fb213581c9cd487fc6e77bf4e54aa6321839fe023b0551ceef706cbc6}

Account: svc.web

Account: svc_app

Account: svc_backup

Account: svc_deploy

Account: svc_iis

Account: svc_monitor

Account: svc_mssql

Account: svc_pki

Account: svc_print

Account: svc_relay

Account: svc_reporting

Account: svc_sql

Account: svc_sql2

Account: svc_web
```


### **Step 4. Extract the flag**


```bash
echo "FLAG1{747fb213581c9cd487fc6e77bf4e54aa6321839fe023b0551ceef706cbc6}" > 1-flag.txt
git add .
git commit -m "1-flag.txt"
git push
```

