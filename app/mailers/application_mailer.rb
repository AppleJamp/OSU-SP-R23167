class ApplicationMailer < ActionMailer::Base
  default from: 'from@example.com' # Nastav výchozího odesílatele
  layout 'mailer' # Použije layout app/views/layouts/mailer.html.erb (a mailer.text.erb)
end