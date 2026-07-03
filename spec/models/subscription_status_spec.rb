require "rails_helper"

RSpec.describe SubscriptionStatus do
  describe ".for" do
    it "returns the class matching the subscription's status" do
      subscription = build(:subscription, status: "canceled")
      expect(SubscriptionStatus.for(subscription)).to be_a(SubscriptionStatus::Canceled)
    end

    it "falls back to Unknown for an unrecognized status" do
      subscription = build(:subscription, status: "weird")
      expect(SubscriptionStatus.for(subscription)).to be_a(SubscriptionStatus::Unknown)
    end
  end

  describe SubscriptionStatus::Base do
    it "raises NotImplementedError for #label" do
      subscription = build(:subscription)
      expect { SubscriptionStatus::Base.new(subscription).label }.to raise_error(NotImplementedError)
    end
  end
end
