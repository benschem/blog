# frozen_string_literal: true

class AddAuthorToArticles < ActiveRecord::Migration[8.0]
  def change
    add_reference :articles, :author, null: false, foreign_key: { to_table: :users } # rubocop:disable Rails/NotNullColumn
  end
end
