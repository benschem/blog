# frozen_string_literal: true

class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]

  rate_limit to: 10, within: 3.minutes, only: :create, with: lambda {
    redirect_to new_session_url, alert: 'Try again later.' # rubocop:disable Rails/I18nLocaleTexts
  }

  def new
    @form_partial = 'sessions/form'
  end

  def create
    if (user = User.authenticate_by(params.permit(:email_address, :password)))
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: 'Incorrect email address or password.' # rubocop:disable Rails/I18nLocaleTexts
    end
  end

  def destroy
    terminate_session
    redirect_to root_path, notice: 'Signed out' # rubocop:disable Rails/I18nLocaleTexts
  end
end
