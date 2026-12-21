# Task 4. Hidden User Attribute Discovery: Finding Sensitive Data in Overlooked User Properties

**Objective**:

Active Directory user objects contain dozens of attributes, many never populated in normal environments. Administrators sometimes leave sensitive data in fields that are easy to overlook. Your goal is to find it.

**Your mission**:

Enumerate user accounts in the domain Identify specific user accounts that may contain hidden data Inspect all available attributes not just the default ones

**Hint**: The target account has an unusual role. Its flag is stored in a common attribute but only visible if you query the right account with explicit property retrieval.

**Repo:**

- GitHub repository: `dlh-cyber_security`
- Directory: `Active_directory/0x01-AD_Basics_And_Concepts`
- File: `4-flag.txt`


## **Solution**:

## **Task 4. Hidden User Attribute Discovery**

This task is similar to Task 1, but instead of restricting our enumeration to service accounts (`svc*`), we will inspect all domain user accounts.

The hint suggests an account with an unusual username, job title, or administrative role.

### **Step 1. Enumerate domain users**

```powershell
Get-ADUser -Filter * |
    Select-Object Name, SamAccountName, Enabled |
    Format-Table -AutoSize


Name                SamAccountName Enabled
----                -------------- -------
Administrator       Administrator     True
Guest               Guest            False
krbtgt              krbtgt           False
John Admin          jadmin            True
Sarah Support       ssupport          True
Mike Manager        mmanager          True
SQL Service Account svc_sql           True
Legacy User         legacy            True
Alice Harris        aharris           True
Bob Recruiter       brecruiter        True
Carol Finance       cfinance         False
David Accountant    daccountant       True
Emma CFO            ecfo              True
Frank Sales         fsales            True
Grace Manager       gmanager         False
Henry Rep           hrep              True
Grace Sales         gsales            True
Backup Service      svc_backup        True
Admin Temp          tempadmin         True
Application Service svc_app           True
IIS Service         svc_iis           True
Old Admin           oldadmin         False
Alice Martin        alice.martin      True
Bob Dupont          bob.dupont        True
Carol White         carol.white       True
David Brown         david.brown       True
SvcBackup           svc.backup        True
SvcWeb              svc.web           True
OldAdmin            old.admin        False
TempUser            temp.user        False
student             student           True
Marcus Webb         mwebb             True
Diana Reeves        dreeves           True
Ryan Foster         rfoster           True
SQL Service         svc_mssql         True
Nathan Cross        ncross            True
Olivia Stone        ostone            True
Victor Hayes        vhayes           False
PKI Service         svc_pki           True
Relay Service       svc_relay         True
Internal Auditor    iauditor          True
Service Reporting   svc_reporting     True
Low Priv User       luser             True
Blake Harper        bh_intern         True
Chloe Mercer        bh_helpdesk       True
Ethan Novak         bh_devops         True
Jordan Martin       jmartin           True
Alex Thornton       bh_sysadmin       True
Morgan Liu          bh_auditor       False
Monitor Service     svc_monitor       True
SQL Service 2       svc_sql2          True
Sam Rivera          pv_intern         True
Laura Chen          pv_helpdesk       True
David Marsh         pv_manager        True
Rachel Kim          pv_auditor       False
Tom Bradley         pv_gpo            True
Print Service       svc_print         True
svc_web             svc_web           True
hr_manager          hr_manager        True
pv_ops              pv_ops            True
svc_deploy          svc_deploy        True
pv_scout            pv_scout          True
labuser             labuser           True
```

For additional context, explicitly request descriptive attributes:

```powershell
Get-ADUser -Filter * -Properties Description, Title, Department |
    Select-Object SamAccountName, Description, Title, Department |
    Format-Table -AutoSize


SamAccountName Description                                                         Title                        Department
-------------- -----------                                                         -----                        ----------
Administrator  Built-in account for administering the computer/domain
Guest          Built-in account for guest access to the computer/domain
krbtgt         Key Distribution Center Service Account
jadmin         IT Administrator - Domain Admin                                     IT Administrator             IT
ssupport       IT Support Technicien                                               Support Technician           IT
mmanager       IT Manager                                                          IT Manager                   IT
svc_sql        SQL Server Service Account
legacy         Legacy account - no kerberos preauth
aharris        HR Specialist                                                                                    HR
brecruiter     Senior Recruiter                                                                                 HR
cfinance       Financial Analyst                                                                                Finance
daccountant    Senior Accountant                                                                                Finance
ecfo           Chied Financial Officer                                                                          Finance
fsales         Sales Representative                                                Sales Rep                    Sales
gmanager       Sales Manager                                                       Sales Manager                Sales
hrep           Junior Sales Representive                                           Junior Sales Rep             Sales
gsales                                                                             Sales team                   Sales
svc_backup     Backup Service Account - Has DCSync rights
tempadmin      Temporary Admin Account
svc_app        Application Service - Password: AppServ1ce!
svc_iis        IIS Web Service Account
oldadmin       Old administrator account - Password never changed
alice.martin   Regular User - Lab Student                                          Developer
bob.dupont     Regular User - Lab Student                                          SysAdmin
carol.white    FLAG4{ab312724162e30809801f7c0490f547317ba8cf3fbc243819264ddf0e52b} HR Manager
david.brown    IT Staff                                                            IT Analyst
svc.backup     FLAG1{747fb213581c9cd487fc6e77bf4e54aa6321839fe023b0551ceef706cbc6} Service
svc.web                                                                            Service
old.admin                                                                          Former Admin
temp.user      DISABLED - Temporary account                                        Temp
student
mwebb
dreeves        Temp password: Reeves@Temp2024
rfoster
svc_mssql
ncross         Network infrastructure — internal ops team                          Network Engineer             Information Technology
ostone         PKI certificate management — security operations                    Security Analyst             Information Security
vhayes         DISABLED — former employee, kept for audit trail                    Senior Accountant            Finance
svc_pki        Active Directory Certificate Services account                       Service Account              Information Technology
svc_relay      Internal authentication relay — network services                    Service Account              Information Technology
iauditor
svc_reporting
luser
bh_intern      New IT trainee — BloodHound collection entry point                  IT Trainee                   Information Technology
bh_helpdesk    Level 2 helpdesk — user management delegation                       Helpdesk Analyst             IT Support
bh_devops      CI/CD pipeline management — server tier access                      DevOps Engineer              Software Development
jmartin        Application release coordination — CI/CD owner                      Release Manager              Software Development
bh_sysadmin    Senior sysadmin — AD infrastructure management                      Senior Systems Administrator Information Technology
bh_auditor     DISABLED — audit account — retained for compliance records          IT Auditor                   Compliance
svc_monitor    Nagios / Zabbix monitoring agent service account                    Service Account              Information Technology
svc_sql2       SQL Server 2022 secondary instance — do not modify                  Service Account              Information Technology
pv_intern      IT intern -- domain joined workstation user                         IT Intern                    Information Technology
pv_helpdesk    INACTIVE -- helpdesk tech -- no logon in 400+ days                  Helpdesk Technician          IT Support
pv_manager     IT Manager -- infrastructure oversight                              IT Manager                   Information Technology
pv_auditor     DISABLED -- former IT auditor -- retained for compliance            IT Auditor                   Compliance
pv_gpo         Desktop deployment engineer -- GPO management                       Desktop Engineer             IT Support
svc_print      Windows Print Spooler service account -- do not modify              Service Account              Information Technology
svc_web        Web service account
hr_manager     HR Manager
pv_ops         PowerView ops helper
svc_deploy     Deployment service account
pv_scout       PowerView scout account
labuser

```

Look for accounts with unusual roles, naming conventions, or descriptions.

### **Step 2. Inspect all user attributes**

```powershell
Get-ADUser -Filter * -Properties * |
    Format-List *
```

This may produce a large amount of output. Attributes worth examining include:

| Attribute                | Intended purpose              |
| ------------------------ | ----------------------------- |
| `Description`            | Account description           |
| `info`                   | Administrative notes          |
| `comment`                | User comments                 |
| `Title`                  | Job title                     |
| `Department`             | Organizational department     |
| `employeeID`             | Employee identifier           |
| `employeeNumber`         | Employee number               |
| `adminDescription`       | Administrative description    |
| `extensionAttribute1-15` | Extended metadata, if present |

### **Step 3. Search for the flag**

Using the methodology established in Tasks 1 and 2, we can filter the output to display only the relevant account and attribute.

```powershell
Get-ADUser -Filter * -Properties * |
    ForEach-Object {
        $match = $_ | Format-List * | Out-String -Stream |
            Select-String -Pattern "FLAG4|PVFLAG4"

        if ($match) {
            Write-Host "`nAccount: $($_.SamAccountName)" -ForegroundColor Cyan
            $match
        }
    }


Account: carol.white

Description                          : FLAG4{ab312724162e30809801f7c0490f547317ba8cf3fbc243819264ddf0e52b}

Account: rfoster
EmployeeNumber                       : FLAG4{4S_R3P_R04ST1NG_M4ST3R_F5}

Account: bh_auditor
otherTelephone                       : {BHFLAG4{D1S4BL3D_M0RG4N_L1U_F4}}

Account: svc_print
mobile                               : PVFLAG4{K3RB3R04ST_W1ND0WS_N4T1V3_F4}
MobilePhone                          : PVFLAG4{K3RB3R04ST_W1ND0WS_N4T1V3_F4}
```

**This is the recommended command for Task 4.**

It enumerates all users, requests their extended properties, and prints only accounts containing a matching flag.

### **Step 4. Extract the flag**

```bash
echo "FLAG4{ab312724162e30809801f7c0490f547317ba8cf3fbc243819264ddf0e52b}" > 4-flag.txt
git add .
git commit -m "4-flag.txt"
git push
```
