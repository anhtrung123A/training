require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    it "requires an email" do
      user = build(:user, email: nil)
      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    it "requires a unique email" do
      create(:user, email: "taken@example.com")
      user = build(:user, email: "taken@example.com")
      expect(user).not_to be_valid
    end

    it "requires a name" do
      user = build(:user, name: nil)
      expect(user).not_to be_valid
    end
  end

  describe ".authenticate" do
    it "returns the user when credentials are correct" do
      user = create(:user, email: "a@example.com", password: "secret123", password_confirmation: "secret123")
      expect(User.authenticate("a@example.com", "secret123")).to eq(user)
    end

    it "returns nil when the password is wrong" do
      create(:user, email: "a@example.com", password: "secret123", password_confirmation: "secret123")
      expect(User.authenticate("a@example.com", "wrong")).to be_nil
    end

    it "returns nil when the user does not exist" do
      expect(User.authenticate("nobody@example.com", "secret123")).to be_nil
    end
  end

  describe "#send_welcome_email" do
    it "delivers a welcome email after creation" do
      expect { create(:user) }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end
  end

  describe "#calculate_billing" do
    it "returns 0 when the user has no subscription" do
      user = create(:user)
      expect(user.calculate_billing).to eq(0)
    end

    it "returns the taxed price of the latest subscription's plan" do
      user = create(:user)
      create(:subscription, user: user, plan: "pro")
      expect(user.calculate_billing).to eq(BillingCalculator.new("pro").taxed_price)
    end
  end

  describe "#process_payment" do
    it "delegates to Subscriptions::PaymentService" do
      user = create(:user)
      subscription = create(:subscription, user: user)
      service = instance_double(Subscriptions::PaymentService, call: true)
      allow(Subscriptions::PaymentService).to receive(:new).with(subscription: subscription).and_return(service)

      expect(user.process_payment(subscription.id)).to eq(true)
      expect(service).to have_received(:call)
    end
  end

  describe "#activate_user" do
    it "marks the user active" do
      user = create(:user, active: false)
      user.activate_user
      expect(user.reload.active).to eq(true)
    end
  end
end
