# frozen_string_literal: true

class UsersController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  wrap_parameters :user, include: User.attribute_names + %i[password password_confirmation]

  def new
    @form_partial = 'users/form'
    @user = User.new
  end

  def create
    existing_user = User.find_by(email_address: create_user_params[:email_address])
    existing_user.destroy if existing_user&.unverified? && existing_user.verification_expired?

    @user = User.new(create_user_params)
    if @user.save!
      start_new_session_for(@user)
      UserMailer.verify_email_address(@user).deliver_later

      # TODO: redirect somewhere else
      redirect_to root_path, notice: 'Signed in successfully' # rubocop:disable Rails/I18nLocaleTexts
    else
      # TODO: redirect somewhere else
      redirect_to root_path, alert: 'Failed to create user' # rubocop:disable Rails/I18nLocaleTexts
    end
  end

  private

  def create_user_params
    params.expect(user: %i[name email_address password password_confirmation])
  end
end
