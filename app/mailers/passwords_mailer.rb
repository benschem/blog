# frozen_string_literal: true

# Email the user about their password
class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: 'Reset your password', to: user.email_address # rubocop:disable Rails/I18nLocaleTexts
  end
end
