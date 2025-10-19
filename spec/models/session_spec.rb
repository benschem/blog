# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Session, type: :model do
  subject(:session) { build(:session) }

  describe 'associations' do
    it { is_expected.to belong_to(:user) }
  end
end
