# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'articles/show', type: :view do
  before do
    assign(:article, Article.create!(
                       title: 'Title',
                       body: 'Body',
                       status: :draft
                     ))
  end

  it 'renders attributes in <p>' do # rubocop:disable RSpec/MultipleExpectations
    render
    expect(rendered).to match(/Title/)
    expect(rendered).to match(/MyText/)
    expect(rendered).to match(/draft/)
  end
end
