# Production secrets

Passerelle has no Rails credentials file. Production secrets are environment
variables set on each Clever Cloud application, so only people with access to
that application can read them. Developers and CI never need them:

- development uses its own Active Record encryption keys
  (`config/environments/development.rb`) and a local `secret_key_base`
  (`tmp/local_secret.txt`);
- the test environment generates random keys at each run
  (`config/environments/test.rb`).

Never copy production values into `.env` files, CI secrets or another
environment. Alpha has its own values.

To try Cellar locally, set `RAILS_STORAGE=cellar` and the `CELLAR_*`
variables of a bucket that holds no production data in `.env.development.local`.

## Variables

`config/environments/production.rb` fails at boot when a required variable is
missing: the deployment fails and Clever Cloud keeps the previous instances
running.

| Variable | Required | Used for | How to get a value |
|----------|----------|----------|--------------------|
| `SECRET_KEY_BASE` | yes | Signed and encrypted cookies, Devise tokens, signed ids | `bin/rails secret` |
| `ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY` | yes | Encrypts users' 2FA secrets; a comma-separated list during a rotation | `bin/rails db:encryption:init` |
| `ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY` | yes | Deterministic encryption (unused today) | `bin/rails db:encryption:init` |
| `ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT` | yes | Derives encryption keys from the primary key | `bin/rails db:encryption:init` |
| `CELLAR_ADDON_HOST` | yes | Document storage endpoint | Set by Clever Cloud when the Cellar add-on is linked |
| `CELLAR_ADDON_KEY_ID` | yes | Document storage access key | Set by Clever Cloud when the Cellar add-on is linked |
| `CELLAR_ADDON_KEY_SECRET` | yes | Document storage secret key | Set by Clever Cloud when the Cellar add-on is linked |
| `CELLAR_BUCKET` | yes | Document bucket | `storage.passerelle-fiscale.fr` in production |
| `SMTP_ADDRESS` | yes | SMTP server | `smtp-relay.brevo.com` |
| `SMTP_PORT` | yes | SMTP port | `587` |
| `SMTP_USER_NAME` | yes | Brevo SMTP login | Brevo › Settings › SMTP & API › SMTP |
| `SMTP_PASSWORD` | yes | Brevo SMTP key | Brevo › Settings › SMTP & API › SMTP |
| `SMTP_DOMAIN` | no | HELO domain | Defaults to `DOMAIN_APP` |
| `APPSIGNAL_PUSH_API_KEY` | no | Monitoring; AppSignal stays off without it | AppSignal › App settings › Push & deploy |

Run the `bin/rails` commands on any machine: they only print random values.

After changing a variable, restart the application on Clever Cloud.

## Rotating secrets

Rotate a secret when someone who could read it leaves, when a machine that held
it is lost, or when it may have leaked.

### `SECRET_KEY_BASE`

Set a new value and restart. Pending password reset and unlock links stop
working, and users may have to sign in again.

### Active Record encryption keys

The primary key encrypts users' 2FA secrets. Replacing it outright would make
every 2FA secret unreadable, so rotate it in three steps:

1. Append a new key to the list, then restart:
   `ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY=<old key>,<new key>`.
   The last key encrypts new values, and every key in the list decrypts.
2. Re-encrypt existing secrets with the new key, on a production instance
   (`clever ssh`):

   ```shell
   bin/rails runner 'User.where.not(otp_secret: nil).find_each(&:encrypt)'
   ```

3. Remove the old key, then restart:
   `ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY=<new key>`.

Keep `ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT` unchanged: changing it
also makes every 2FA secret unreadable.

### Cellar

Linked applications receive the add-on's keys automatically. Check the Cellar
add-on dashboard for a way to regenerate them, or ask Clever Cloud support.
Restart the application once the keys change.

### Brevo SMTP key

1. In Brevo › Settings › SMTP & API › SMTP, generate a new SMTP key.
2. Set it as `SMTP_PASSWORD`, restart, and check that an email goes out
   (a password reset, for example).
3. Delete the old key in Brevo.

### AppSignal

Create a push API key for the Passerelle application in AppSignal, set it as
`APPSIGNAL_PUSH_API_KEY`, restart, and check that data still arrives. Then
revoke the old key; ask AppSignal support if it is an organization key shared
with other applications.
