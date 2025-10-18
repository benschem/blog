# frozen_string_literal: true

# A blog post
class Article < ApplicationRecord
  EXCERPT_LENGTH = 115

  belongs_to :author, class_name: 'User', inverse_of: :articles

  enum :status, { draft: 0, published: 1 }, default: :draft

  validates :title, presence: true, uniqueness: true
  validates :body, presence: true
  validates :status, presence: true

  def excerpt
    body.truncate(EXCERPT_LENGTH)
  end
end
