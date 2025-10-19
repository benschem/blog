# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user, password: 'secret123') }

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
end
