class NewsletterSubscription < ApplicationRecord
  attr_accessor :consent

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, length: { maximum: 254 },
    format: { with: URI::MailTo::EMAIL_REGEXP },
    uniqueness: { case_sensitive: false }
  validates :consent, acceptance: { accept: "1" }, on: :create
  validates :consented_at, presence: true
end
