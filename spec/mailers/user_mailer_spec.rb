# frozen_string_literal: true

require 'rails_helper'

RSpec.describe UserMailer, type: :mailer do
  let(:user) { create(:user) }

  describe '#verify_email_address' do
    subject(:mail) { described_class.verify_email_address(user) }

    describe 'the email headers' do
      let(:email_subject) { 'Please verify your email address' }
      let(:app_email_address) { 'no-reply@afterthebootcamp.dev' }

      it 'includes the email subject' do
        expect(mail.subject).to eq(email_subject)
      end

      it "addressed to the user's email" do
        expect(mail.to).to eq([user.email_address])
      end

      it 'sent from the app emailaddress' do
        expect(mail.from).to eq([app_email_address])
      end
    end

    describe 'the email body' do
      let(:email_body_text) { 'verify your email address' }

      it 'includes explanatory text' do
        expect(mail.body.encoded).to include(email_body_text)
      end

      context 'when user has a name' do
        it "includes the user's name" do
          expect(mail.body.encoded).to include(user.name)
        end
      end
    end
  end
end
