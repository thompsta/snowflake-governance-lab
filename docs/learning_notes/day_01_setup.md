# Day 01: Snowflake CLI setup and OAuth troubleshooting

## What we learned

We configured the `governance-dev` connection with browser-based OAuth, worked around a Windows credential-cache error, and resolved a mismatch between the configured username and the browser-authenticated user. The connection then worked.

Disabling token caching means separate CLI commands can each require browser sign-in. For SQL work, an interactive CLI session lets us sign in once and run multiple statements or scripts on the same connection.

## OAuth connection configuration

On this Windows installation, the CLI configuration is at:

```text
%LOCALAPPDATA%\snowflake\config.toml
```

The following example uses placeholders for account and user details. Keep the actual authentication configuration outside Git.

```toml
[connections.governance-dev]
account = "<organization>-<account_name>"
user = "<snowflake_username>"
authenticator = "OAUTH_AUTHORIZATION_CODE"
oauth_scope = "refresh_token"
oauth_enable_refresh_tokens = true
client_store_temporary_credential = false
```

- `authenticator` selects the OAuth authorization-code flow, which uses browser sign-in.
- `oauth_scope = "refresh_token"` requests a refresh token.
- `oauth_enable_refresh_tokens = true` enables using a refresh token to renew access.
- `client_store_temporary_credential` controls whether tokens are saved locally for later CLI invocations. We set it to `false` to bypass the Windows error below. Refresh-token settings alone do not preserve sign-in across separate commands when caching is disabled.

Test the connection from PowerShell:

```powershell
snow connection test -c governance-dev
```

`-c governance-dev` selects saved connection settings; it does not resume an existing session.

## Error 1: Windows credential storage failure

The initial connection attempt failed with:

```text
(1783, 'CredWrite', 'The stub received bad data')
```

This matched a reported Snowflake connector bug: OAuth tokens can exceed the Windows Credential Manager credential-blob limit of 2,560 bytes. The affected code does not catch the Windows exception, so the cache write can abort the connection attempt.

During troubleshooting, the installed versions were Snowflake CLI `3.35.0` and Python connector `4.8.1`. The CLI pinned that connector version. The upstream issue reports a fix in connector `5.0.0`; that fix was not installed or tested during this session.

We changed only this setting under `[connections.governance-dev]`:

```toml
client_store_temporary_credential = false
```

This bypassed the failing token-cache write while preserving OAuth authentication. The tradeoff is repeated browser sign-in for separate CLI invocations. Before restoring caching, verify that the installed CLI bundles a connector version containing the fix.

## Error 2: OAuth username mismatch

After disabling caching, Snowflake returned:

```text
390309 (08001): The user you were trying to authenticate as differs
from the user tied to the access token.
```

This means the identity configured in the connection does not match the identity authenticated through the browser. An email address is not necessarily the Snowflake username, and an existing browser session may belong to a different user.

In a Snowsight SQL worksheet for the intended account, inspect the current identity:

```sql
SELECT CURRENT_USER(), CURRENT_ACCOUNT_NAME();
```

Compare the results with the configured account and user. If necessary, inspect the user's `LOGIN_NAME` as well: Snowflake user names and login names can differ. Correct the connection's `user` setting or sign out of the browser and authenticate as the intended user, then repeat the connection test.

The connection was confirmed working after this troubleshooting step. The final username and exact correction were not recorded in the chat.

## Separate warning: encoding mismatch

The CLI also printed:

```text
Encoding mismatch detected. Run 'snow helpers detect-encoding' for more details.
```

This warning was separate from both authentication errors. Inspect the encoding configuration with:

```powershell
snow helpers detect-encoding
```

To enable Python UTF-8 mode for commands launched from the current PowerShell session:

```powershell
$env:PYTHONUTF8 = "1"
```

This is a session-scoped environment setting, not a persistent change to the PowerShell profile. The chat did not confirm that the warning was resolved.

## Use an interactive SQL session

From the repository root, start the SQL prompt without `-q` or `-f`:

```powershell
snow sql -c governance-dev
```

Complete browser sign-in, then enter SQL directly at the CLI prompt:

```sql
SELECT CURRENT_USER(), CURRENT_ACCOUNT(), CURRENT_ROLE();
SELECT CURRENT_DATABASE(), CURRENT_SCHEMA(), CURRENT_WAREHOUSE();
```

The connection stays open until you exit. Session context changes such as `USE ROLE`, `USE DATABASE`, and `USE WAREHOUSE` apply to later statements on that connection.

To run repository scripts from the SQL prompt, use `!source`. These commands execute the files; review each script and confirm the account and role before running it in the personal trial.

```text
!source sql/00_bootstrap/01_warehouse.sql
!source sql/01_databases/01_databases.sql
!source sql/03_sample_data/01_tables.sql
!source sql/04_tags/01_tags.sql
```

These relative paths assume the CLI was launched from the repository root. Enter the directives in the interactive SQL prompt, not directly in PowerShell.

To close the session and return to PowerShell:

```text
exit
```

Separate commands such as the following each create a new connection and, with caching disabled, can trigger a new browser sign-in:

```powershell
snow sql -c governance-dev -q "SELECT CURRENT_USER();"
snow sql -c governance-dev -f sql/01_databases/01_databases.sql
```

The interactive session is useful for SQL statements and SQL files. It does not establish a shared login session for other `snow` commands launched separately from PowerShell.

## References

- [Project setup and safety](../setup.md)
- [Managing Snowflake connections](https://docs.snowflake.com/en/developer-guide/snowflake-cli/connecting/configure-connections)
- [Windows OAuth credential-cache bug and reported fix](https://github.com/snowflakedb/snowflake-connector-python/issues/2930)
- [Snowflake OAuth error codes](https://docs.snowflake.com/en/user-guide/oauth-snowflake-overview)
- [Interactive SQL command reference](https://docs.snowflake.com/en/developer-guide/snowflake-cli/command-reference/sql-commands/sql)
- [Executing SQL and using !source](https://docs.snowflake.com/en/developer-guide/snowflake-cli/sql/execute-sql)
