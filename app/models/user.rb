# frozen_string_literal: true

# Users can be authors, commentors and subscribers
class User < ApplicationRecord
  include EmailAddressVerification

  has_email_address_verification
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :articles, dependent: :restrict_with_error, foreign_key: :author_id, inverse_of: :author

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :name, with: ->(n) { n.strip.squeeze(' ') }

  validates :name,
            presence: true,
            length: { minimum: 2, maximum: 70 },
            format: {
              with: /\A[\p{L}\p{M}\s'.-]+\z/,
              message: 'can only include letters, spaces, hyphens, apostrophes, and periods' # rubocop:disable Rails/I18nLocaleTexts
            }
end
