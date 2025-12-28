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

  included do
    scope :unverified_for_over_a_week, -> { where(verified_at: nil).where(verification_sent_at: ...7.days.ago) }
    # TODO: implement periodic clean up job -> User.unverified_for_over_a_week.destroy_all!
    # Not urgent because users can reclaim unverified email addresses -> see controller
    # TODO: implement verified scope

    after_commit :require_email_address_verification, if: :new_user_or_email_updated?
  end

  def email_address_verification_token
    generate_token_for(:email_address_verification)
  end

  def verify!
    return false if verification_link_expired? || verified?

    update!(verified_at: Time.current)
  end

  def verified?
    !verified_at.nil?
  end

  def unverified?
    verified_at.nil?
  end

  def stale?
    unverified? && verification_sent_at? && verification_sent_at < 7.days.ago
  end

  private

  def verification_link_expired?
    verification_sent_at && verification_sent_at < EmailAddressVerification::TOKEN_EXPIRES_IN.ago
  end

  def new_user_or_email_updated?
    new_user? || saved_change_to_email_address?
  end

  def new_user?
    persisted? == false
  end

  def require_email_address_verification
    update!(verified_at: nil)
    UserMailer.verify_email_address(self).deliver_later
  end
end
