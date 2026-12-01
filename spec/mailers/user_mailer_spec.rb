require "rails_helper"

RSpec.describe UserMailer, type: :mailer do
  describe "welcome" do
    let(:user) { build(:user) }

    let(:mail) { UserMailer.with(user: user).welcome }

    it "renders the headers" do
      expect(mail.subject).to eq("Welcome to Baba Yaga's library")
      expect(mail.to).to eq([ user.email_address ])
      expect(mail.from).to eq([ "from@example.com" ])
    end

    it "greets the user by first name in both parts" do
      expect(mail.html_part.body.to_s).to include(user.first_name)
      expect(mail.text_part.body.to_s).to include(user.first_name)
    end
  end
end
