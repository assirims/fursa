# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV["MAILER_FROM"].presence || ENV["GMAIL_USERNAME"].presence || "noreply@fursa.local" }
  layout "mailer"
end
