# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Sessions', type: :request do
  let(:user) { create(:user, password: 'password') }

  describe 'POST /session' do
    context 'with valid credentials' do
      before do
        post session_path, params: { email_address: user.email_address, password: 'password' }
      end

      it 'sets the current user agent in the session' do
        expect(Session.last.user_agent).to eq(request.user_agent)
      end

      it 'sets the current IP address in the session' do
        expect(Session.last.ip_address).to eq(request.remote_ip)
      end

      it 'sets the current user account in the session' do
        expect(Session.last.user).to eq(user)
      end

      it 'redirects to root_path' do
        expect(response).to redirect_to(root_path)
      end

      it 'sets a flash notice' do
        expect(flash[:notice]).to eq('Signed in successfully.')
      end
    end

    context 'with invalid credentials' do
      before do
        post session_path, params: { email_address: user.email_address, password: 'wrong' }
      end

      it 'does not set the user_id' do
        expect(session[:user_id]).to be_nil
      end

      it 're-renders the sign-in form' do
        expect(response).to redirect_to(new_session_path)
      end

      it 'sets a flash alert' do
        expect(flash[:alert]).to eq('Invalid email address or password.')
      end
    end
  end
end
