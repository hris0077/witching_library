# Preview all emails at http://localhost:3000/rails/mailers/user_mailer
class UserMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/user_mailer/welcome
  def welcome
    user = User.new(first_name: "Anna", email_address: "anna@example.com")
    UserMailer.with(user: user).welcome
  end
end
