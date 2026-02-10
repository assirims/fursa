# frozen_string_literal: true

class UserMailer < ApplicationMailer
  # Sends password reset email. Does not reveal whether email exists (security).
  # @param user [User] recipient (must respond to email)
  # @param token [String] raw reset token for URL
  def password_reset(user:, token:)
    @user = user
    @reset_url = edit_password_reset_url(token)
    @expiry_hours = (PasswordResetService::TOKEN_EXPIRY / 3600).to_i

    mail(
      to: user.email,
      subject: "Reset your password"
    )
  end
end
