# frozen_string_literal: true

# Users can be authors, commentors and subscribers
# == Schema Information
#
# Table name: users
#
#  id                   :integer          not null, primary key
#  email_address        :string           not null, uniquely indexed
#  name                 :string           not null
#  password_digest      :string           not null
#  verification_sent_at :datetime
#  verified             :boolean          default(FALSE), not null
#  verified_at          :datetime
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#
# Indexes
#
#  index_users_on_email_address  (email_address) UNIQUE
#
class User < ApplicationRecord
  include EmailAddressVerification

  has_email_address_verification
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :articles, dependent: :restrict_with_error, foreign_key: :author_id, inverse_of: :author

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :name, with: ->(n) { n.strip.squeeze(' ') }

  validates :name,  presence: true,
                    length: { minimum: 2, maximum: 70 },
                    format: {
                      with: /\A[\p{L}\p{M}\s'.-]+\z/,
                      message: 'can only include letters, spaces, hyphens, apostrophes, and periods' # rubocop:disable Rails/I18nLocaleTexts
                    }

  validates :email_address, presence: true,
                            uniqueness: { case_insensitive: true },
                            format: { with: URI::MailTo::EMAIL_REGEXP, message: 'is not a valid email format' } # rubocop:disable Rails/I18nLocaleTexts

  after_commit :require_email_address_verification, if: :new_user_or_email_address_updated?

  scope :too_long_without_verifying, -> { where(verified_at: nil).where(verification_sent_at: ...7.days.ago) }
  # TODO: implement periodic clean up job -> User.too_long_without_verifying.destroy_all!
  # Not urgent because users can reclaim unverified email addresses -> see controller

  def verify!
    return false if verification_expired? || verified?

    update!(verified_at: Time.current)
  end

  def verified?
    verified_at.present?
  end

  def unverified?
    verified_at.nil?
  end

  private

  def verification_expired?
    return false unless verification_sent_at

    expires_at = verification_sent_at + EmailAddressVerification::TOKEN_EXPIRES_IN
    Time.current < expires_at
  end

  def new_user_or_email_address_updated?
    persisted? == false || saved_change_to_email_address?
  end

  def require_email_address_verification
    update!(verified_at: nil)
    UserMailer.verify_email_address(self).deliver_later
  end
end
