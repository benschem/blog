# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

puts 'Deleting users...'
User.destroy_all

puts 'Creating user...'
user = User.create!(
  email_address: 'benschembri@gmail.com',
  password: '123456',
  name: 'Ben Schembri'
)
puts "Created: #{user.name}"

puts 'Deleting articles...'
Article.destroy_all

puts 'Creating articles...'
10.times do
  article = Article.new(
    title: Faker::TvShows::TheITCrowd.quote,
    body: Faker::Markdown.sandwich(sentences: 26, repeat: 6),
    status: [:draft, :published].sample
  )
  article.author = user
  article.published_at = rand(2.years).seconds.ago if article.published?
  begin
    article.save!
  rescue ActiveRecord::RecordInvalid
    puts 'Amending duplicate title...'
    article.title += "z"
  end
  puts "Created: #{article.title}"
end

puts 'Done.'
