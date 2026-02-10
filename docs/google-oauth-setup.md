# Google OAuth Setup

## Overview
"Sign in with Google" uses OAuth 2.0. Configure credentials in Google Cloud Console, then add them to `.env`.

## 1. Google Cloud Console

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a project or select an existing one
3. **APIs & Services** → **Credentials** → **Create Credentials** → **OAuth client ID**
4. Application type: **Web application**
5. Name: e.g. `Fursa`
6. **Authorized JavaScript origins** (add exactly these):
   - `http://localhost:3000` (development)
   - `https://yourdomain.com` (production)
7. **Authorized redirect URIs** (add exactly these—no trailing slash, exact match):
   - `http://localhost:3000/auth/google_oauth2/callback` (development)
   - `https://yourdomain.com/auth/google_oauth2/callback` (production)

   ⚠️ If you use `http://127.0.0.1:3000`, add that too—Google treats localhost and 127.0.0.1 differently!
8. Save and copy **Client ID** and **Client Secret**

## 2. OAuth Consent Screen

1. **APIs & Services** → **OAuth consent screen**
2. User type: **External** (or **Internal** for Google Workspace only)
3. Add scopes: `email`, `profile`, `openid`

## 3. Environment Variables

Add to `.env`:

```bash
GOOGLE_CLIENT_ID=your-client-id.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=your-client-secret
```

## 4. Run Migration

```bash
rails db:migrate
```

## 5. Install Gems

```bash
bundle install
```

## Flow

1. User clicks "Sign in with Google" on `/sign_in`
2. Redirects to Google sign-in
3. Google redirects to `/auth/google_oauth2/callback` with auth code
4. OmniAuth exchanges code for user info
5. We find or create the user, set JWT, redirect to home
