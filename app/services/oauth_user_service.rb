# frozen_string_literal: true

# Finds or creates a user from OAuth provider data.
class OauthUserService
  class << self
    # @param auth [OmniAuth::AuthHash] from request.env["omniauth.auth"]
    # @param reserved_username [String, nil] optional username from signup step 1
    # @return [User, Symbol] user and :created or :found
    # @raise [ArgumentError] if email missing or invalid
    def find_or_create_from_oauth(auth, reserved_username: nil)
      info = auth["info"] || auth[:info] || {}
      email = (info["email"] || info[:email])&.to_s&.strip&.downcase
      raise ArgumentError, "Email is required" if email.blank?

      provider = (auth["provider"] || auth[:provider]).to_s
      uid = (auth["uid"] || auth[:uid]).to_s

      user = User.find_by(provider: provider, uid: uid)

      if user
        return [user, :found]
      end

      user = User.find_by(email: email)
      if user
        user.update!(provider: provider, uid: uid)
        return [user, :found]
      end

      user = create_oauth_user(auth, provider, uid, email, reserved_username: reserved_username)
      [user, :created]
    end

    private

    def create_oauth_user(auth, provider, uid, email, reserved_username: nil)
      info = auth["info"] || auth[:info] || {}
      name = (info["name"] || info[:name])&.to_s.presence
      username = if reserved_username.present? && UsernameAvailabilityService.available?(reserved_username)
        UsernameAvailabilityService.normalize(reserved_username)
      else
        raw_username = username_from_email(email) || email.split("@").first || "user"
        unique_username(raw_username)
      end

      User.create!(
        provider: provider,
        uid: uid,
        email: email,
        username: username,
        name: name,
        password: SecureRandom.urlsafe_base64(32)
      )
    end

    def username_from_email(email)
      email.split("@").first&.gsub(/[^a-zA-Z0-9_]/, "_")
    end

    def unique_username(base)
      candidate = base.to_s[0, 45]
      candidate = "user" if candidate.blank?

      return candidate if User.where(username: candidate).none?

      suffix = 1
      loop do
        try = "#{candidate}_#{suffix}"
        return try if User.where(username: try).none?
        suffix += 1
      end
    end
  end
end
