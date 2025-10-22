# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { create(:user, password: 'secret123') }

  describe 'password' do
    it { is_expected.to have_secure_password }

    it 'is invalid without a password on create' do
      user = build(:user, password: nil)
      expect(user).not_to be_valid
    end

    it 'authenticates with the correct password' do
      expect(user.authenticate('secret123')).to eq(user)
    end

    it 'does not authenticates with an incorrect password' do
      expect(user.authenticate('wrong')).to be_falsey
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

  describe '#verify!' do
    before do
      user.verify!
    end

    it 'records the time the user verified their email address' do
      expect(user.verified_at).to be_truthy
    end
  end

  describe '#verified?' do
    context 'when user has verified their email address' do
      before do
        user.update!(verified_at: 1.hour.ago.to_date)
      end

      it 'returns true' do
        expect(user.verified?).to be(true)
      end
    end

    context 'when user has not verified their email address' do
      before do
        user.update!(verified_at: nil)
      end

      it 'returns false' do
        expect(user.verified?).to be(false)
      end
    end
  end

  describe '#unverified?' do
    context 'when user has verified their email address' do
      before do
        user.update!(verified_at: 1.hour.ago)
      end

      it 'returns false' do
        expect(user.unverified?).to be(false)
      end
    end

    context 'when user has not verified their email address' do
      before do
        user.update!(verified_at: nil)
      end

      it 'returns true' do
        expect(user.unverified?).to be(true)
      end
    end
  end

  describe '#verification_expired?' do
    let(:expired_timestamp) do
      EmailAddressVerification::TOKEN_EXPIRES_IN.ago.to_date + 10.minutes
    end

    before do
      user.update!(verified_at: expired_timestamp)
    end

    context 'when verification link has expired' do
      before do
        user.update!(verified_at: nil)
      end

      it 'returns true' do
        expect(user.unverified?).to be(true)
      end
    end

    context 'when user is verified' do
      before do
        user.update!(verified_at: Date.yesterday)
      end

      it 'returns false' do
        expect(user.unverified?).to be(false)
      end
    end
  end
end
