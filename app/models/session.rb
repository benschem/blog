# frozen_string_literal: true

# A user session
class Session < ApplicationRecord
  belongs_to :user
end
