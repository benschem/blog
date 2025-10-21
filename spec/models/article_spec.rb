# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Article, type: :model do
  subject(:article) do
    described_class.new(
      title: Faker::Lorem.sentence(word_count: 7).capitalize,
      body: Faker::Lorem.paragraphs(number: 8, supplemental: true).join("\n\n"),
      status: :draft,
      published_at: '2025-10-13 22:48:08',
      author: build(:user)
    )
  end

  describe 'associations' do
    it { is_expected.to belong_to(:author).class_name('User').inverse_of(:articles) }
  end

  describe 'enums' do
    it { is_expected.to define_enum_for(:status).with_values(draft: 0, published: 1).with_default(:draft) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_uniqueness_of(:title) }
    it { is_expected.to validate_presence_of(:body) }
    it { is_expected.to validate_presence_of(:status) }
  end

  describe '#excerpt' do
    it "returns the first #{Article::EXCERPT_LENGTH} characters of the article body" do
      expect(article.excerpt.length).to eq(Article::EXCERPT_LENGTH)
    end
  end
end
