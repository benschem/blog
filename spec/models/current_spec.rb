# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Current, type: :model do
  subject(:current) { described_class.new }

  it 'has a session attribute' do
    expect(described_class.new).to respond_to(:session)
  end

  describe 'delegations' do
    it { is_expected.to delegate_method(:user).to(:session).allow_nil }
  end

  it "returns the session's user when present" do
    user = instance_double(User)
    session = instance_double(Session, user: user)
    model = described_class.new(session: session)

    expect(model.user).to eq(user)
  end

  it 'returns nil when session is nil' do
    model = described_class.new(session: nil)
    expect(model.user).to be_nil
  end
end
