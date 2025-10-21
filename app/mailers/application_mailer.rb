# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: 'no-reply@afterthebootcamp.dev'
  layout 'mailer'
end
