# frozen_string_literal: true

# Email the user about their password
class UserMailer < ApplicationMailer
  def verify_email_address(user)
    @user = user
    @user.update!(verification_sent_at: Time.current)

    mail subject: 'Please verify your email address', to: user.email_address # rubocop:disable Rails/I18nLocaleTexts
  end
end
