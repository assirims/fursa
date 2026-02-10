# frozen_string_literal: true

# JWT Service - Pure Ruby implementation without gems
# Implements JWT encoding and decoding using Ruby standard library
class JwtService
  ALGORITHM = "HS256"
  TYP = "JWT"

  class << self
    # Encode a payload into a JWT token
    # @param payload [Hash] The data to encode
    # @param expires_in [Integer] Expiration time in seconds (default: 7 days)
    # @return [String] The JWT token
    def encode(payload, expires_in: 7.days)
      now = Time.now.to_i
      payload = payload.merge(
        iat: now,
        exp: now + expires_in.to_i
      )

      header = { alg: ALGORITHM, typ: TYP }
      encoded_header = base64_url_encode(header.to_json)
      encoded_payload = base64_url_encode(payload.to_json)

      signature = sign(encoded_header, encoded_payload)
      encoded_signature = base64_url_encode(signature)

      "#{encoded_header}.#{encoded_payload}.#{encoded_signature}"
    end

    # Decode and verify a JWT token
    # @param token [String] The JWT token to decode
    # @return [Hash] The decoded payload, or nil if invalid
    def decode(token)
      parts = token.split(".")
      return nil unless parts.length == 3

      encoded_header, encoded_payload, encoded_signature = parts

      # Verify signature
      expected_signature = sign(encoded_header, encoded_payload)
      actual_signature = base64_url_decode(encoded_signature)
      return nil unless secure_compare(expected_signature, actual_signature)

      # Decode payload
      payload_json = base64_url_decode(encoded_payload)
      payload = JSON.parse(payload_json, symbolize_names: true)

      # Check expiration
      return nil if payload[:exp] && Time.now.to_i > payload[:exp]

      payload
    rescue JSON::ParserError, ArgumentError
      nil
    end

    private

    # Base64 URL-safe encoding (without padding)
    def base64_url_encode(data)
      Base64.urlsafe_encode64(data, padding: false)
    end

    # Base64 URL-safe decoding
    def base64_url_decode(data)
      # Add padding if needed
      data += "=" * (4 - data.length % 4) if data.length % 4 != 0
      Base64.urlsafe_decode64(data)
    end

    # Create HMAC-SHA256 signature
    def sign(encoded_header, encoded_payload)
      data = "#{encoded_header}.#{encoded_payload}"
      OpenSSL::HMAC.digest("SHA256", secret_key, data)
    end

    # Get secret key from credentials or environment variable
    def secret_key
      @secret_key ||= begin
        key = Rails.application.credentials.dig(:jwt, :secret_key) ||
              ENV.fetch("JWT_SECRET_KEY") { Rails.application.secret_key_base }
        raise "JWT secret key not configured" if key.blank?
        key
      end
    end

    # Constant-time string comparison to prevent timing attacks
    def secure_compare(a, b)
      return false unless a.bytesize == b.bytesize

      result = 0
      a.bytes.zip(b.bytes) { |x, y| result |= x ^ y }
      result.zero?
    end
  end
end
