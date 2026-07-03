require "rails_helper"

RSpec.describe Subscription, type: :model do
  describe "#status_label" do
    it "returns 'In Trial' while trial has not expired" do
      subscription = build(:subscription, status: "trial", trial_end_date: Date.today + 5)
      expect(subscription.status_label).to eq("In Trial")
    end

    it "returns 'Unknown' when trial status has no trial_end_date" do
      subscription = build(:subscription, status: "trial", trial_end_date: nil)
      expect(subscription.status_label).to eq("Unknown")
    end

    it "returns 'Active' when active and not past end_date" do
      subscription = build(:subscription, status: "active", end_date: Date.today + 5)
      expect(subscription.status_label).to eq("Active")
    end

    it "returns 'Past Due' when active but end_date has passed" do
      subscription = build(:subscription, status: "active", end_date: Date.today - 1)
      expect(subscription.status_label).to eq("Past Due")
    end

    it "returns 'Past Due' when status is explicitly past_due" do
      subscription = build(:subscription, status: "past_due")
      expect(subscription.status_label).to eq("Past Due")
    end

    it "returns 'Canceled' when status is canceled" do
      subscription = build(:subscription, status: "canceled")
      expect(subscription.status_label).to eq("Canceled")
    end

    it "returns 'Suspended' when status is suspended" do
      subscription = build(:subscription, status: "suspended")
      expect(subscription.status_label).to eq("Suspended")
    end

    it "returns 'Unknown' for an unrecognized status" do
      subscription = build(:subscription, status: "something_else")
      expect(subscription.status_label).to eq("Unknown")
    end
  end

  describe "#amount_in_cents" do
    it "converts dollars to cents" do
      subscription = build(:subscription, amount: 9.99)
      expect(subscription.amount_in_cents).to eq(999)
    end
  end

  describe "#renew_payment" do
    it "delegates to the owning user's process_payment" do
      subscription = create(:subscription)
      expect(subscription.user).to receive(:process_payment).with(subscription.id)
      subscription.renew_payment
    end
  end

  describe "#days_remaining" do
    it "returns the number of days until end_date" do
      subscription = build(:subscription, end_date: Date.today + 7)
      expect(subscription.days_remaining).to eq(7)
    end
  end
end
