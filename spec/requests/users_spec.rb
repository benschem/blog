# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Users', type: :request do
  describe 'GET /new' do
    before { get new_user_url }

    it 'renders a successful response' do
      expect(response).to be_successful
    end
  end

  describe 'POST /users' do
    context 'with valid parameters' do
      let(:request) { post users_url, params: { user: valid_attributes } }

      it 'creates a new Article' do
        expect { request }.to change(User, :count).by(1)
      end

      it 'redirects to the created user' do
        expect(response).to redirect_to(user_url(User.last))
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new User' do
        expect do
          post users_url, params: { user: invalid_attributes }
        end.not_to change(User, :count)
      end

      it "renders a response with 422 status (i.e. to display the 'new' template)" do
        post users_url, params: { user: invalid_attributes }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end
  end
end
