# Password Reset Flow

## Overview

Secure forgot-password flow with token-based reset links. No external gems; uses Rails built-ins and standard library.

## Flow

1. **Request reset** (`GET /password_reset`) – User enters email
2. **Create reset** (`POST /password_reset`) – If email exists, generate token, send email
3. **Reset form** (`GET /password_reset/:token/edit`) – User sets new password
4. **Update** (`PATCH /password_reset/:token`) – Validate token, update password, invalidate token

## Security

- **No email enumeration**: Same success message whether the email exists or not
- **Digested tokens**: SHA256 digest stored in DB; raw token sent only by email
- **Time-limited**: Tokens expire after 1 hour (`PasswordResetService::TOKEN_EXPIRY`)
- **Single-use**: Token is invalidated after a successful password change

## Gmail Configuration

To send password reset emails via Gmail, add these to your `.env` file:

```bash
# Gmail SMTP (for password reset emails)
GMAIL_USERNAME=your-email@gmail.com
GMAIL_APP_PASSWORD=your-16-char-app-password
```

**Creating a Gmail App Password:**
1. Enable [2-Step Verification](https://myaccount.google.com/security) on your Google Account
2. Go to **Google Account → Security → App passwords**
3. Create a new app password for "Mail"
4. Copy the 16-character password and use it as `GMAIL_APP_PASSWORD`

The email will contain a link to reset the password (e.g. `http://localhost:3000/password_reset/TOKEN/edit`). For production, set:

```bash
MAILER_HOST=yourdomain.com
MAILER_FROM=noreply@yourdomain.com
```

## Database

Run the migration:
```bash
rails db:migrate
```

Fields added to `users`:
- `reset_password_digest` – SHA256 hash of token
- `reset_password_sent_at` – Timestamp for expiration
