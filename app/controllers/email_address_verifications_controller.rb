# frozen_string_literal: true

class EmailAddressVerificationsController < ApplicationController
  allow_unauthenticated_access only: %i[show]

  def show
    user = User.find_by_email_address_verification_token(params[:token]) # rubocop:disable Rails/DynamicFindBy

    if user&.verified?
      redirect_to root_path, notice: 'Your email is already verified.' # rubocop:disable Rails/I18nLocaleTexts
    elsif user&.verify!
      redirect_to root_path, notice: 'Your email has been verified successfully.' # rubocop:disable Rails/I18nLocaleTexts
    else
      redirect_to root_path, alert: 'Something went wrong. Please try again.' # rubocop:disable Rails/I18nLocaleTexts
    end
  end
end
