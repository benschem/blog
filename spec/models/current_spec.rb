# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Current, type: :model do
  subject(:current) { described_class }

  describe '#session' do
    it 'has a session attribute' do
      expect(current).to respond_to(:session)
    end
  end

  describe '#user' do
    context 'when session is nil' do
      let(:session) { nil }

      it 'returns nil' do
        expect(current.user).to be_nil
      end
    end

    context 'when session exists without a user' do
      let(:session) { build(:session, user: nil) }

      before { current.session = session }

      it 'returns nil' do
        expect(current.user).to be_nil
      end
    end

    context 'when session exists with a user' do
      let(:session) { build(:session, user: user) }
      let(:user) { build(:user) }

      before { current.session = session }

      it "returns the session's user" do
        expect(current.user).to eq(user)
      end
    end
  end
end
