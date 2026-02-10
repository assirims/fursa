# frozen_string_literal: true

module ApplicationHelper
  PROFILE_DOMAIN = "fursa.ai"

  def profile_url_domain
    PROFILE_DOMAIN
  end
  # Whether the user has accepted or rejected cookies (banner can be hidden).
  def cookie_consent_given?
    cookies[:cookie_consent].present?
  end

  # User accepted all cookies.
  def cookie_consent_all?
    cookies[:cookie_consent] == "all"
  end

  # User rejected non-essential cookies.
  def cookie_consent_essential?
    cookies[:cookie_consent] == "essential"
  end
end
