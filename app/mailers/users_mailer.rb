# frozen_string_literal: true

# Email the user about their password
class UsersMailer < ApplicationMailer
  def confirm(user)
    @user = user
    mail subject: 'Confirm your email address', to: user.email_address # rubocop:disable Rails/I18nLocaleTexts
  end
end
