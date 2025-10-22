# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'VerifyEmailAddresses', type: :request do
  describe 'GET /verify_email_address' do
    let(:user) { create(:user) }

    context 'when the user is already verified' do
      let(:token) { user.email_address_verification_token }

      before do
        user.verify!
        get verify_email_address_path, params: { token: token }
      end

      it 'redirects to the root path' do
        expect(response).to redirect_to(root_path)
      end

      it 'sets a flash notice' do
        expect(flash[:notice]).to eq('Email address is already verified.')
      end
    end

    context 'when the user can be verified' do
      let(:token) { user.email_address_verification_token }

      before { get verify_email_address_path, params: { token: token } }

      it 'redirects to the root path' do
        expect(response).to redirect_to(root_path)
      end

      it 'sets a flash notice' do
        expect(flash[:notice]).to eq('Email address verified successfully.')
      end

      it 'marks the user as verified' do
        expect(user.reload).to be_verified
      end
    end

    context 'when the token is invalid' do
      before { get verify_email_address_path, params: { token: 'invalid-token' } }

      it 'redirects to the root path' do
        expect(response).to redirect_to(root_path)
      end

      it 'sets a flash alert' do
        expect(flash[:alert]).to eq('Something went wrong. Please try again.')
      end
    end

    context 'when the token does not match any user' do
      before do
        allow(User).to receive(:find_by_email_address_verification_token).and_return(nil)
        get verify_email_address_path, params: { token: 'this-will-not-be-checked' }
      end

      it 'redirects to the root path' do
        expect(response).to redirect_to(root_path)
      end

      it 'sets a flash alert' do
        expect(flash[:alert]).to eq('Something went wrong. Please try again.')
      end
    end
  end
end
