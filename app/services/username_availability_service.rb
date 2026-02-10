# frozen_string_literal: true

class UsernameAvailabilityService
  class << self
    def available?(username)
      return false if username.blank?

      normalized = normalize(username)
      return false if normalized.blank?

      !User.exists?(username: normalized)
    end

    def normalize(username)
      username.to_s.strip.downcase
    end
  end
end
