# Task 1. Vulnerability Checker

Create a module that checks if a target system is vulnerable to the MS17-010 (EternalBlue) vulnerability

- Choose the MS17-010 vulnerability
- Write a script to check if the target system is vulnerable to MS17-010.
- Implement the logic to determine if the target is vulnerable.
- Provide meaningful output indicating the presence or absence of the vulnerability.
- Including the target `IP RHOST`

Output:
```bash
msf6 > use auxiliary/scanner/ms17_010_checker
msf6 auxiliary(scanner/ms17_010_checker) > set RHOST 172.31.128.202
RHOST => 172.31.128.202
msf6 auxiliary(scanner/ms17_010_checker) > run
[*] Checking 172.31.128.202 for MS17-010 vulnerability
[+] 172.31.128.202 is vulnerable to MS17-010.
[*] Auxiliary module execution completed

```

**Repo:**

- GitHub repository: `dlh-cyber_security`
- Directory: `vulnerability_research_exploitation/0x04_metasploit_scripting`
- File: `vulnerability_checker.rb`

---

## **Solution**


The previous scan identified TCP port **445 as open on** `192.168.56.102`, which means the SMB service is reachable and can be tested for MS17-010.

However, an open SMB port does not imply that the system is vulnerable.

## **1. Understanding MS17-010 (EternalBlue)**

MS17-010 is a Microsoft security bulletin released on March 14, 2017, addressing several vulnerabilities in the SMBv1 protocol, including CVE-2017-0144, commonly associated with EternalBlue.

| Property          | Value                 |
| ----------------- | --------------------- |
| Vulnerability     | EternalBlue           |
| CVE               | CVE-2017-0144         |
| Security bulletin | MS17-010              |
| Protocol          | SMBv1                 |
| Transport         | TCP                   |
| Default port      | 445                   |
| Potential impact  | Remote code execution |
| Module type       | Auxiliary scanner     |

Metasploit already provides a dedicated MS17-010 detection module. It can assess the target's patch status through SMB responses without executing a payload. We can reuse that detection logic in our custom Ruby module rather than manually constructing SMB packets.

## **2.** `vulnerability_checker.rb`

The implementation uses Metasploit's existing `smb_ms17_010` auxiliary module and interprets its results.

```rb

class MetasploitModule < Msf::Auxiliary
  include Msf::Auxiliary::Scanner

  def initialize(info = {})
    super(update_info(info,
      'Name' => 'MS17-010 Vulnerability Checker',
      'Description' => 'Checks SMB patch status using the built-in MS17-010 scanner.',
      'Author' => ['Student'],
      'License' => MSF_LICENSE,
      'References' => [['MSB', 'MS17-010'], ['CVE', '2017-0144']]
    ))
  end

  def run_host(ip)
    print_status("Checking #{ip} for MS17-010 vulnerability")
    scanner = framework.modules.create('auxiliary/scanner/smb/smb_ms17_010')

    unless scanner
      print_error('The built-in MS17-010 scanner is unavailable.')
      return
    end

    output = Rex::Ui::Text::Output::Buffer.new

    Msf::Simple::Auxiliary.run_simple(scanner,
      'Options' => {
        'RHOSTS' => ip,
        'RPORT' => 445,
        'THREADS' => 1,
        'CHECK_ARCH' => false,
        'CHECK_DOPU' => false,
        'CHECK_PIPE' => false
      },
      'LocalInput' => user_input,
      'LocalOutput' => output,
      'RunAsJob' => false
    )

    result = output.dump_buffer

    if result.include?('Host is likely VULNERABLE to MS17-010!')
      print_good("#{ip} is vulnerable to MS17-010.")
    elsif result.include?('Host does NOT appear vulnerable.')
      print_status("#{ip} does not appear vulnerable to MS17-010.")
    else
      print_error("Could not determine MS17-010 status for #{ip}.")
    end

    vprint_status(result) unless result.empty?
  rescue StandardError => e
    print_error("Check failed for #{ip}: #{e.message}")
  end
end

```

## **3. Understanding the implementation**

| Component                  | Purpose                                                               |
| -------------------------- | --------------------------------------------------------------------- |
| `Msf::Auxiliary::Scanner`  | Provides target configuration, validation and scanning functionality. |
| `run_host(ip)`             | Executes the check against the configured target.                     |
| `framework.modules.create` | Instantiates an existing Metasploit module.                           |
| `run_simple`               | Executes the auxiliary module programmatically.                       |
| `Output::Buffer`           | Captures the original module's output.                                |
| `dump_buffer`              | Retrieves the captured output.                                        |
| `CHECK_ARCH`               | Disables additional architecture detection.                           |
| `CHECK_DOPU`               | Disables additional DoublePulsar detection.                           |
| `CHECK_PIPE`               | Disables additional named pipe enumeration.                           |
| `rescue StandardError`     | Handles execution errors.                                             |

The `Msf::Auxiliary::Scanner` mixin automatically provides the `RHOSTS` parameter, with `RHOST` as an alias. There is no need to register it manually.

### **Program logic**

An important distinction in vulnerability research is that **failure to detect a vulnerability is not equivalent to confirmation of its absence.**

This is why the script handles three possible outcomes rather than just two. A connection timeout, authentication failure or unsupported SMB protocol should not automatically classify a machine as patched.

## **4. Project structure**

There is a small inconsistency in the assignment: the submission filename is `vulnerability_checker.rb`, but the expected Metasploit module name is `ms17_010_checker`.

Metasploit derives module names from their file paths. To satisfy both requirements, we retain the submission file `vulnerability_checker.rb` and copy it into the module directory under the expected name `ms17_010_checker.rb`.

```
~ ─ modules/
   └── auxiliary/
       └── scanner/
           ├── custom_port_scanner.rb
           └── ms17_010_checker.rb
```





Copy the file to the Metasploit module directory:

```bash
cp vulnerability_checker.rb modules/auxiliary/scanner/ms17_010_checker.rb
```

Check the Ruby syntax:

```bash
ruby -c modules/auxiliary/scanner/ms17_010_checker.rb

# Syntax OK
```

```
Syntax OK
```

## **5. Testing with Metasploit**

Using your Windows target from Task 0:

```
msfconsole
```

Inside Metasploit:

```
loadpath modules
use auxiliary/scanner/ms17_010_checker
set RHOST 192.168.56.102
show options
run
```

Result:

```bash
msfconsole

. . .

       =[ metasploit v6.5.7-dev                                 ]
+ -- --=[ 2,711 exploits - 1,366 auxiliary - 2,616 payloads     ]
+ -- --=[ 437 post - 57 encoders - 14 nops - 13 evasion         ]

Metasploit Documentation: https://docs.metasploit.com/
The Metasploit Framework is a Rapid7 Open Source Project

[*] Starting persistent handler(s)...
msf > loadpath modules
Loaded 2 modules:
    2 auxiliary modules
msf > use auxiliary/scanner/ms17_010_checker
msf auxiliary(scanner/ms17_010_checker) > set RHOST 192.168.56.102
RHOST => 192.168.56.102
msf auxiliary(scanner/ms17_010_checker) > show options

Module options (auxiliary/scanner/ms17_010_checker):

   Name     Current Setting  Required  Description
   ----     ---------------  --------  -----------
   RHOSTS   192.168.56.102   yes       The target host(s), see https://docs.metasploit.com/docs/using-metasploit/basics/using-metasploit.html
   THREADS  1                yes       The number of concurrent threads (max one per host)


View the full module info with the info, or info -d command.

msf auxiliary(scanner/ms17_010_checker) > run
[*] Checking 192.168.56.102 for MS17-010 vulnerability
/usr/share/metasploit-framework/vendor/bundle/ruby/3.3.0/gems/recog-3.1.37/lib/recog/fingerprint/regexp_factory.rb:34: warning: nested repeat operator '+' and '?' was replaced with '*' in regular expression
[+] 192.168.56.102 is vulnerable to MS17-010.
[*] Scanned 1 of 1 hosts (100% complete)
[*] Auxiliary module execution completed
msf auxiliary(scanner/ms17_010_checker) >
```

> Tip of the day: For debugging, enable verbose output:

```
set VERBOSE true
run
```

## **6. Double-checking your results with Nmap**

Just as we independently validated Task 0 using Nmap, we can do the same for Task 1 using Nmap's existing vulnerability detection script:

```bash
nmap -p 445 --script smb-vuln-ms17-010 192.168.56.102

# Starting Nmap 7.991 ( https://nmap.org ) at 2026-12-10 20:45 +0100
# Nmap scan report for 192.168.56.102
# Host is up (0.0014s latency).
#
# PORT    STATE SERVICE
# 445/tcp open  microsoft-ds
# MAC Address: 08:00:27:E7:38:22 (Oracle VirtualBox virtual NIC)
#
# Host script results:
# | smb-vuln-ms17-010:
# |   VULNERABLE:
# |   Remote Code Execution vulnerability in Microsoft SMBv1 servers (ms17-010)
# |     State: VULNERABLE
# |     IDs:  CVE:CVE-2017-0143
# |     Risk factor: HIGH
# |       A critical remote code execution vulnerability exists in Microsoft SMBv1
# |        servers (ms17-010).
# |
# |     Disclosure date: 2017-03-14
# |     References:
# |       https://cve.mitre.org/cgi-bin/cvename.cgi?name=CVE-2017-0143
# |       https://technet.microsoft.com/en-us/library/security/ms17-010.aspx
# |_      https://blogs.technet.microsoft.com/msrc/2017/05/12/customer-guidance-for-wannacrypt-attacks/
#
# Nmap done: 1 IP address (1 host up) scanned in 0.75 seconds
```

> Note: We could also compare your custom module against Metasploit's original checker:

```
use auxiliary/scanner/smb/smb_ms17_010
set RHOST 192.168.56.102
run
```

The three methods should produce consistent vulnerability assessments under equivalent test conditions.

## **7. Port scanning vs. vulnerability scanning**

|                   | Task 0            | Task 1                  |
| ----------------- | ----------------- | ----------------------- |
| Objective         | Service discovery | Vulnerability detection |
| OSI layer         | Layer 4           | Layer 7                 |
| Mechanism         | TCP connection    | SMB protocol assessment |
| Scope             | Port range        | Specific service        |
| Result            | Open ports        | Vulnerability status    |
| Payload execution | No                | No                      |

Task 0 established that a network service is accessible. Task 1 goes one abstraction layer higher and investigates whether that service exhibits evidence of a particular security vulnerability.


