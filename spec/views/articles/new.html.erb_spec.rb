# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'articles/new', type: :view do
  before do
    assign(:article, Article.new(
                       title: 'Title',
                       body: 'Body',
                       status: :draft
                     ))
  end

  it 'renders new article form' do # rubocop:disable RSpec/ExampleLength
    render

    assert_select 'form[action=?][method=?]', articles_path, 'post' do
      assert_select 'input[name=?]', 'article[title]'

      assert_select 'textarea[name=?]', 'article[body]'

      assert_select 'input[name=?]', 'article[status]'
    end
  end
end
