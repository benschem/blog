# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) do
    described_class.new(
      name: 'Donald Duck',
      email_address: 'donald@duck.com',
      password: 'password123'
    )
  end

  describe 'password authentication' do
    it { is_expected.to have_secure_password }

    context 'without a password' do
      let(:user) { build(:user, password: nil) }

      it 'is invalid' do
        expect(user).not_to be_valid
      end
    end

    context 'with a password' do
      it 'authenticates with the correct password' do
        expect(user.authenticate('password123')).to eq(user)
      end

      it 'does not authenticates with an incorrect password' do
        expect(user.authenticate('wrong')).to be_falsey
      end
    end
  end

  describe 'associations' do
    it { is_expected.to have_many(:sessions).dependent(:destroy) }

    it do
      expect(user)
        .to have_many(:articles)
        .dependent(:restrict_with_error)
        .with_foreign_key(:author_id)
        .inverse_of(:author)
    end
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_length_of(:name).is_at_least(2).is_at_most(70) }

    context 'when validating :name' do
      it 'allows real names' do
        valid_names = ['Homer Simpson', "Seamus O'Toole", 'Anne-Marie Picard', 'M. Smith']

        valid_names.each do |name|
          user.name = name
          expect(user).to be_valid, "#{name.inspect} should be valid"
        end
      end

      it 'does not allow handles or aliases' do
        invalid_names = ['roxybabe69', 'amy@shark', '!!!', '']

        invalid_names.each do |name|
          user.name = name
          expect(user).not_to be_valid, "#{name.inspect} should be invalid"
        end
      end
    end
  end

  describe 'normalizations' do
    describe ':email_address' do
      before do
        user.update(email_address: '  EXAMPLE@Email.COM ')
        user.validate
      end

      it 'downcases and strips the email address' do
        expect(user.email_address).to eq('example@email.com')
      end
    end

    describe ':name' do
      before do
        user.update(name: '  Homer    Simpson  ')
        user.validate
      end

      it 'strips and squeezes spaces in the name' do
        expect(user.name).to eq('Homer Simpson')
      end
    end
  end

  describe 'callbacks' do
    describe 'after_commit :require_email_address_verification' do
      let(:user) { build(:user, email_address: 'old@email.com') }
      let(:mailer) { instance_double(ActionMailer::MessageDelivery, deliver_later: true) }

      before do
        allow(UserMailer).to receive(:verify_email_address).and_return(mailer)
      end

      context 'when user is new' do
        before do
          user.save!
        end

        it 'sends a verification email' do
          expect(UserMailer).to have_received(:verify_email_address).with(user)
        end
      end

      context 'when user updates email address' do
        before do
          user.update(verified_at: 3.days.ago)
          user.save!
          user.update!(email_address: 'new@email.com')
        end

        it 'sends a verification email' do
          expect(UserMailer).to have_received(:verify_email_address).with(user).twice
        end

        it 'resets verification status' do
          expect(user.verified_at).to be_nil
        end
      end

      context 'when user is updated but email is unchanged' do
        before do
          user.save!
          user.update!(verified_at: 3.days.ago)
          user.update!(name: 'New Name')
        end

        it 'does not send a verification email' do
          expect(UserMailer).to have_received(:verify_email_address).with(user).once
        end

        it 'does not reset verification status' do
          expect(user.verified_at).not_to be_nil
        end
      end
    end
  end

  describe 'scopes' do
    describe '.unverified_for_over_a_week' do
      let!(:recent_user)   { create(:user, :unverified, verification_sent_at: 2.days.ago) }
      let!(:old_user)      { create(:user, :unverified, verification_sent_at: 8.days.ago) }
      let!(:verified_user) { create(:user, :verified, verification_sent_at: 8.days.ago) }

      it 'includes unverified users whose verification email was sent more than 7 days ago' do
        expect(described_class.unverified_for_over_a_week).to include(old_user)
      end

      it 'excludes unverified users whose verification email was sent less than 7 days ago' do
        expect(described_class.unverified_for_over_a_week).not_to include(recent_user)
      end

      it 'excludes verified users' do
        expect(described_class.unverified_for_over_a_week).not_to include(verified_user)
      end
    end
  end

  describe '#verify!' do
    context 'when user is unverified' do
      let(:user) { create(:user, :unverified) }

      before do
        user.verify!
      end

      it "verifies the user's email address" do
        expect(user.verified_at).to be_truthy
      end
    end

    context 'when verification email link is expired' do
      let(:too_long) { EmailAddressVerification::TOKEN_EXPIRES_IN + 1.hour }

      before do
        user.update!(verification_sent_at: too_long.ago)
        user.verify!
      end

      it "does not verify the user's email address" do
        expect(user.verified_at).to be_nil
      end
    end

    context 'when user is already verified' do
      let(:user) { create(:user, verified_at: Time.zone.yesterday) }
      let(:original_timestamp) { user.verified_at }

      before do
        user.verify!
      end

      it 'does not change the verified at timestamp' do
        expect(user.verified_at).to eq(original_timestamp)
      end
    end
  end

  describe '#verified?' do
    context 'when user has verified their email address' do
      let(:user) { create(:user, :verified) }

      before do
        user.verify!
      end

      it 'returns true' do
        expect(user.verified?).to be(true)
      end
    end

    context 'when user has not verified their email address' do
      let(:user) { create(:user, :unverified, verification_sent_at: 1.hour.ago) }

      it 'returns false' do
        expect(user.verified?).to be(false)
      end
    end
  end

  describe '#unverified?' do
    context 'when user has not verified their email address' do
      let(:user) { build(:user, :unverified) }

      it 'returns true' do
        expect(user.unverified?).to be(true)
      end
    end

    context 'when user has verified their email address' do
      let(:user) { create(:user, :verified) }

      it 'returns false' do
        expect(user.unverified?).to be(false)
      end
    end
  end

  describe '#verification_expired?' do
    let(:expired_timestamp) do
      EmailAddressVerification::TOKEN_EXPIRES_IN.ago.to_date + 10.minutes
    end

    context 'when verification link has expired' do
      before do
        user.update!(verification_sent_at: expired_timestamp)
      end

      it 'returns true' do
        expect(user.reload.unverified?).to be(true)
      end
    end

    context 'when user is verified' do
      before do
        user.save!
        user.update!(verified_at: Time.zone.yesterday)
      end

      it 'returns false' do
        expect(user.reload.unverified?).to be(false)
      end
    end
  end

  describe '#stale?' do
    context 'when user is unverified' do
      context 'when the verification email was sent over a week ago' do
        let(:user) { create(:user, :unverified, verification_sent_at: 8.days.ago) }

        it 'returns true' do
          expect(user).to be_stale
        end
      end

      context 'when the verification email was sent under a week ago' do
        let(:user) { create(:user, :unverified, verification_sent_at: 1.day.ago) }

        it 'returns false' do
          expect(user).not_to be_stale
        end
      end
    end

    context 'when user is verified' do
      it 'returns false' do
        expect(user).not_to be_stale
      end
    end
  end
end
