# frozen_string_literal: true

FactoryBot.define do
  factory :article do
    title { 'MyString' }
    body { 'MyText' }
    status { 1 }
    published_at { '2025-10-13 22:48:08' }
  end
end
