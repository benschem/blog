# frozen_string_literal: true

class AddUniqueIndexToArticleTitle < ActiveRecord::Migration[8.0]
  def change
    add_index :articles, :title, unique: true
  end
end
