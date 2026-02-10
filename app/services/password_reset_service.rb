# frozen_string_literal: true

# Generates and verifies password reset tokens.
# Uses token digest (SHA256) in DB - raw token sent via email only.
class PasswordResetService
  TOKEN_EXPIRY = 1.hour

  class << self
    # Generate a reset token for the user, store digest, return raw token.
    # @param user [User]
    # @return [String, nil] raw token to send in email, or nil if user not found
    def generate_token_for(user)
      raw_token = SecureRandom.urlsafe_base64(32)
      digest = token_digest(raw_token)

      user.update!(
        reset_password_digest: digest,
        reset_password_sent_at: Time.current
      )

      raw_token
    end

    # Find user by valid token. Returns user if token valid and not expired.
    # @param raw_token [String]
    # @return [User, nil]
    def find_user_by_token(raw_token)
      return nil if raw_token.blank?

      digest = token_digest(raw_token)
      user = User.find_by(reset_password_digest: digest)

      return nil unless user
      return nil if reset_expired?(user)

      user
    end

    # Invalidate reset token after successful password change.
    # @param user [User]
    def invalidate_reset_token(user)
      user.update!(
        reset_password_digest: nil,
        reset_password_sent_at: nil
      )
    end

    # @param user [User]
    def reset_expired?(user)
      return true unless user.reset_password_sent_at

      user.reset_password_sent_at < TOKEN_EXPIRY.ago
    end

    private

    def token_digest(raw_token)
      Digest::SHA256.hexdigest(raw_token)
    end
  end
end
