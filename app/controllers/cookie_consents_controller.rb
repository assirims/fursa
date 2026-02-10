# frozen_string_literal: true

# Handles cookie consent (GDPR-style banner).
# Stores user choice: "all" (accept) or "essential" (reject).
class CookieConsentsController < ApplicationController
  COOKIE_NAME = :cookie_consent
  COOKIE_EXPIRY = 1.year

  def accept
    set_consent_cookie("all")
    redirect_back fallback_location: root_path, notice: "Cookies accepted."
  end

  def reject
    set_consent_cookie("essential")
    redirect_back fallback_location: root_path, notice: "Only essential cookies will be used."
  end

  private

  def set_consent_cookie(value)
    cookies[COOKIE_NAME] = {
      value: value,
      expires: COOKIE_EXPIRY.from_now,
      path: "/",
      same_site: :lax
    }
  end
end
