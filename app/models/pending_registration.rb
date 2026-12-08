class PendingRegistration < ApplicationRecord
  def generate_code
    code = SecureRandom.random_number(1_000_000).to_s.rjust(6, "0")
    self.code_digest = self.class.digest(code)
    self.expires_at = 10.minutes.from_now
    self.attempts = 0
    code
  end

  def valid_code?(code)
    expires_at.future? && attempts < 5 && code.to_s.match?(/\A\d{6}\z/) &&
      ActiveSupport::SecurityUtils.secure_compare(code_digest, self.class.digest(code.to_s))
  end

  def self.digest(code)
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.key_generator.generate_key("registration-code"), code)
  end
end
