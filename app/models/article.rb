# frozen_string_literal: true

# A blog post
# == Schema Information
#
# Table name: articles
#
#  id           :integer          not null, primary key
#  body         :text
#  published_at :datetime
#  status       :integer          default("draft")
#  title        :string           uniquely indexed
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  author_id    :integer          not null, indexed
#
# Indexes
#
#  index_articles_on_author_id  (author_id)
#  index_articles_on_title      (title) UNIQUE
#
# Foreign Keys
#
#  author_id  (author_id => users.id)
#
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
