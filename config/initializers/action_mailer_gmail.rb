# frozen_string_literal: true

# Gmail SMTP configuration for sending emails (e.g. password reset).
# Set GMAIL_USERNAME and GMAIL_APP_PASSWORD in .env to enable.
#
# To create a Gmail App Password:
# 1. Enable 2-Step Verification on your Google Account
# 2. Go to Google Account > Security > App passwords
# 3. Generate a new app password for "Mail"
Rails.application.configure do
  if ENV["GMAIL_USERNAME"].present? && ENV["GMAIL_APP_PASSWORD"].present?
    config.action_mailer.delivery_method = :smtp
    config.action_mailer.smtp_settings = {
      address: "smtp.gmail.com",
      port: 587,
      domain: "gmail.com",
      user_name: ENV["GMAIL_USERNAME"],
      password: ENV["GMAIL_APP_PASSWORD"],
      authentication: :plain,
      enable_starttls_auto: true,
      open_timeout: 5,
      read_timeout: 5
    }
    config.action_mailer.raise_delivery_errors = true
  end
end
