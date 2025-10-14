# frozen_string_literal: true

# A blog post
class Article < ApplicationRecord
  enum :status, { draft: 0, published: 1 }, default: :draft

  validates :title, presence: true, uniqueness: true
  validates :body, presence: true
  validates :status, presence: true

  def excerpt
    ActionView::Base.full_sanitizer.sanitize(body).truncate(200)
  end
end
