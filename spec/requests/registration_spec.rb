require 'rails_helper'

RSpec.describe "Registration", type: :request do
  context "POST /registration/create" do
    let(:params) do
      {
        user: {
          first_name: "Anna",
          last_name: "Petrova",
          email_address: "anna@example.com",
          password: "secret123",
          password_confirmation: "secret123"
        }
      }
    end

    it "enqueues a welcome email" do
      expect {
        post registration_path, params: params
      }.to have_enqueued_mail(UserMailer, :welcome).with(params: { user: having_attributes(email_address: "anna@example.com") }, args: [])
    end
  end
end
