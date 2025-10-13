# frozen_string_literal: true

class ChangeColumnDefaultForStatus < ActiveRecord::Migration[8.0]
  def change
    change_column_default :articles, :status, 0 # rubocop:disable Rails/ReversibleMigration
  end
end
