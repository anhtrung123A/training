require "rails_helper"

RSpec.describe UserAuthenticator do
  describe "#call" do
    it "returns the user when credentials match" do
      user = create(:user, email: "a@example.com", password: "secret123", password_confirmation: "secret123")
      expect(UserAuthenticator.new("a@example.com", "secret123").call).to eq(user)
    end

    it "returns nil for a wrong password" do
      create(:user, email: "a@example.com", password: "secret123", password_confirmation: "secret123")
      expect(UserAuthenticator.new("a@example.com", "wrong").call).to be_nil
    end

    it "returns nil when no user matches the email" do
      expect(UserAuthenticator.new("nobody@example.com", "secret123").call).to be_nil
    end
  end
end
