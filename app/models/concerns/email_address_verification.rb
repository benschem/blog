# frozen_string_literal: true

# Verify a User's email address with a token that can be sent in an email and used to find the User
module EmailAddressVerification
  extend ActiveSupport::Concern

  TOKEN_EXPIRES_IN = 24.hours

  class_methods do
    def has_email_address_verification # rubocop:disable Naming/PredicatePrefix
      generates_token_for(:email_address_verification, expires_in: TOKEN_EXPIRES_IN)

      define_singleton_method(:find_by_email_address_verification_token) do |token|
        find_by_token_for(:email_address_verification, token)
      end
    end
  end

  def email_address_verification_token
    generate_token_for(:email_address_verification)
  end
end
