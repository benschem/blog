# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email_address { Faker::Internet.email }
    password { Faker::Internet.password(min_length: 6) }

    trait :verified do
      email_verified_at { Time.current }
    end

    trait :unverified do
      email_verified_at { nil }
    end
  end
end
