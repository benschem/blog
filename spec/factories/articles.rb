# frozen_string_literal: true

FactoryBot.define do
  factory :article do
    title { Faker::Lorem.sentence(word_count: 7).capitalize }
    body { Faker::Lorem.paragraphs(number: 8, supplemental: true).join("\n\n") }
    status { 0 }
    published_at { '2025-10-13 22:48:08' }
    author factory: %i[user]
  end
end
