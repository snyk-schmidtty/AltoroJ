Fixes for security vulnerablities in AltoroJ. Details for the issues can be found in `rift.log`.

Issue 1:
Derive the debit account's ownership from the server-side session user (user.getAccounts()) and never from a client-supplied cookie. Enforce ownership inside DBUtil.transferFunds. Check that the balance is sufficient and that the amount is finite and positive. Accept transfers only via POST, and require a per-session anti-CSRF token.

Issue 2:
In DBUtil.transferFunds, verify that debitActId is one of the accounts owned by the user returned by getUserInfo(username), using user.getAccounts() or a query filtered on USERID. Reject the transfer if it is not. In the servlet path, take the account list from the server-side session user instead of the cookie.

Issue 3:
Use a PreparedStatement with bound parameters. Parse the dates strictly as yyyy-MM-dd and bind them as Timestamp values. Stop returning driver exception messages to the client.

Issue 4:
Log exceptions server-side and return generic error messages with appropriate status codes. Also handle a null result from lookupAccount explicitly by returning 403 or 404.

Issue 5:
Make the API require an authenticated session. Resolve the account through the session user's own accounts, for example user.lookupAccount(id), and return 403 or 404 when the account does not belong to that user. Do the same in getLastTenTransactions and showLastTenTransactions. Consider an overload such as Account.getAccount(user, id) that enforces ownership.

Issue 7:
Remove the hardcoded password. Store a salted hash of the admin credential in configuration or a secret store, and verify it with a constant-time comparison. Add rate limiting and lockout. Call request.changeSessionId() or invalidate the session and create a new one on successful login.

Issue 9:
Use PreparedStatement with bound parameters in addUser, addSpecialUser and addAccount. Hash the stored passwords. Enforce server-side authorization on the admin endpoints. Return generic error messages and log the details server-side instead of returning e.toString().

Issue 11:
Have ApiAuthFilter set a SecurityContext or request property carrying the authenticated username. In each resource method, load the caller's User and verify the requested account ID is one of the caller's accounts (user.lookupAccount) before returning data. Return 403 if it is not.

Issue 12:
Add a per-session random CSRF token. Embed it in the admin forms and validate it in AdminServlet.doPost and AdminAPI. Also check the Origin or Referer header, set SameSite=Lax or Strict on the session cookie, and consider requiring the current admin password before password resets.

Issue 13:
Require an authenticated session with an authorized role, such as an admin or the feedback owner, before returning feedback. Use unguessable identifiers, or restrict reads to the submitter. Build the JSON response with a JSON library instead of string concatenation.

Issue 14:
Use PreparedStatement with bound parameters in DBUtil.getTransactions. Parse and validate startDate and endDate as dates before use. Verify that the requested accounts belong to the user, and handle a null lookupAccount result. Stop returning raw SQLException messages to clients.

Issue 15:
Reject amounts that are NaN, infinite or <= 0 in TransferAPI, doApiTransfer and DBUtil.transferFunds. Check that the debit account belongs to the authenticated user. Check that the available balance covers the amount. Use BigDecimal for money, and run the updates in a single database transaction.

Issue 16:
Add per-account and per-IP throttling with lockout or backoff on the login endpoint. Remove the hardcoded jsmith bypass in DBUtil.isValidUser. Stop lowercasing passwords. Store hashed passwords (bcrypt or argon2) instead of plaintext.

Issue 17:
Use a PreparedStatement with bound parameters for the UPDATE. Require an authenticated session and tie the username to the session user, or require an admin role. Verify the old password before changing it. Stop returning raw SQL exception text to clients.

Issue 19:
Remove the hardcoded credential. Store passwords with a salted adaptive hash such as bcrypt or argon2 and verify them in code. Stop lowercasing passwords. Add per-account and per-IP lockout or rate limiting. Do not log submitted passwords.

Issue 21:
Call request.changeSessionId() after successful authentication and before storing the user. Alternatively, invalidate the old session and create a new one. Also invalidate the session on logout.

Issue 22:
Resolve the authenticated user from the request. Reject unauthenticated callers with 401. Use user.lookupAccount(accountNo) to confirm the account belongs to the caller before reading the balance or transactions, and return 403 or 404 if it does not. Apply the same check to GET /{accountNo}/transactions.

Issue 23:
Run the whole transfer in one DB transaction: setAutoCommit(false), then commit or rollback. Update balances atomically with a parameterized `UPDATE ACCOUNTS SET BALANCE = BALANCE + ? WHERE ACCOUNT_ID = ?`, or use SELECT ... FOR UPDATE. Reject NaN, Infinity and non-positive amounts before building any SQL. Use PreparedStatement throughout.

Issue 24:
Build the response with JSONObject (put name, email, subject and message, then call toString()) so values are escaped. Validate that feedbackId is numeric and return 400 for bad input. Return 404 when no feedback is found. Do not echo exception messages to the client. Add X-Content-Type-Options: nosniff.

Issue 25:
Upgrade to maintained versions. Use commons-codec 1.16 or later, commons-lang 2.6 or the official org.apache.commons:commons-lang3, a current Derby release, and a current json4j. Replace log4j 1.x with log4j-core 2.x at a patched version or with reload4j. Remove the com.hynnet fork. Replace the unmanaged WEB-INF/lib jars with managed dependencies. Enable Gradle dependency verification and run an SCA scan in CI. Move to the 'implementation' and 'compileOnly' configurations and a supported Java version.

Issue 26:
Remove the hardcoded jsmith bypass in isValidUser. Do not seed default credentials, or force a password change on first login. Store salted password hashes (bcrypt, Argon2 or PBKDF2) and verify them with a constant-time comparison. Widen the password column to fit the hash.

Issue 27:
Use a PreparedStatement with bound parameters for the INSERT in DBUtil.storeFeedback, and remove the manual escapeSql calls.

Issue 28:
Log the exception server-side. Return a generic message such as "An internal error occurred" in both ApiAuthFilter and LoginAPI. Do not include e.getLocalizedMessage() in the response body.

Issue 30:
Issue opaque, random, server-stored session tokens, or signed tokens such as JWT/HMAC with an expiry and a revocation mechanism. Never put the password in the token. Have the filter validate the token against the session store or verify its signature, and enforce the 'Bearer ' scheme strictly. Serve the API over HTTPS only.

Issue 31:
Return a generic error message to the client and log the exception server-side. If a message must be returned, build the response with JSONObject (which escapes values) and set the content type to application/json. Null-check the enableAdminFunctions property. Return 400 for client errors.

Issue 32:
In showLastTenTransactions and getLastTenTransactions, get the user with OperationsUtil.getUser(request). Use user.lookupAccount(Long.parseLong(accountNo)) or an equivalent ownership check, and return 403 or 404 if the account is not one of the user's accounts. Apply the same check in getAccountBalance. Make the error check use startsWith("Error"), or have the helper throw an exception. Do not return exception messages to the client.

Issue 33:
HTML-encode `txtEmail` before inserting it into the response, for example with OWASP Encoder `Encode.forHtml` or `StringEscapeUtils.escapeHtml4`. Validate that the value looks like an email address. Do not rely on the Referer or session step check as an XSS defense.

Issue 34:
Make getConnection() synchronized, or use an initialization-on-demand holder for the singleton. Use a connection pool or DataSource and a per-request connection instead of one shared static Connection. Close Statements and ResultSets with try-with-resources. Run initDB() exactly once, guarded by a lock, and never against a production database.

Issue 36:
Do not trust client-supplied account lists. Always derive the user's accounts server-side from the session user (user.getAccounts()). If a cookie is kept, sign it with an HMAC and bind it to the user. Enforce an ownership check in DBUtil.transferFunds. Validate and escape fields when parsing.

Issue 37:
Catch NumberFormatException and NullPointerException, and validate the input fields. Return generic error messages and log the details server-side. Build responses with a JSON library so output is escaped and well-formed, and set the JSON content type on every response.

Issue 38:
Do not use a client cookie for authorization. Take the accounts from the server-side session User object. If a cookie must stay, call setHttpOnly(true), setSecure(true) and setPath, and sign it with an HMAC or encrypt it. Validate the debit account against user.getAccounts().
