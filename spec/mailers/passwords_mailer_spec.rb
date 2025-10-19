# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PasswordsMailer, type: :mailer do
  let(:user) { create(:user) }

  describe '#reset' do
    subject(:mail) { described_class.reset(user) }

    describe 'the email headers' do
      let(:email_subject) { 'Reset your password' }
      let(:app_email_address) { 'no-reply@afterthebootcamp.dev' }

      it 'includes the subject' do
        expect(mail.subject).to eq(email_subject)
      end

      it "addressed to the user's email" do
        expect(mail.to).to eq([user.email_address])
      end

      it 'is sent from the app email address' do
        expect(mail.from).to eq([app_email_address])
      end

      describe 'the email body' do
        let(:email_body_text) { 'reset your password' }
        let(:reset_link) { 'http://example.com/passwords/' }

        it 'includes explanatory text' do
          expect(mail.body.encoded).to include(email_body_text)
        end

        it 'includes the reset link' do
          expect(mail.body.encoded).to include(reset_link)
        end

        it 'includes the signed token' do
          expect(mail.body.encoded).to include(user.signed_id(purpose: :password_reset))
        end
      end
    end
  end
end
