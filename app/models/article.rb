# frozen_string_literal: true

# A blog post
class Article < ApplicationRecord
  enum :status, { draft: 0, published: 1 }, default: :draft

  validates :title, presence: true, uniqueness: true
  validates :body, presence: true
end
