# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email_address { Faker::Internet.email }
    password { Faker::Internet.password(min_length: 6) }

    trait :verified do
      verification_sent_at { Time.zone.yesterday }
      after(:create) do |user|
        # Intentionally skip callbacks to preserve verified_at for test data
        user.update_column(:verified_at, Time.current) # rubocop:disable Rails/SkipsModelValidations
      end
    end

    trait :unverified do
      verified_at { nil }
    end
  end
end
