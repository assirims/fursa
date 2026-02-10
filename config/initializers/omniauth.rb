# frozen_string_literal: true

# Google OAuth. Set GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET in .env
# Redirect URI must exactly match Google Cloud Console:
#   Dev:  http://localhost:3000/auth/google_oauth2/callback
#   Prod: https://yourdomain.com/auth/google_oauth2/callback
Rails.application.config.middleware.use OmniAuth::Builder do
  provider :google_oauth2,
    ENV["GOOGLE_CLIENT_ID"],
    ENV["GOOGLE_CLIENT_SECRET"],
    scope: "email,profile,openid",
    prompt: "select_account"
end

OmniAuth.config.allowed_request_methods = %i[get post]
OmniAuth.config.silence_get_warning = true
