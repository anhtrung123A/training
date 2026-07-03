require "rails_helper"

RSpec.describe BillingCalculator do
  describe "#price" do
    it "returns the price for a known plan" do
      expect(BillingCalculator.new("pro").price).to eq(29.99)
    end

    it "returns 0 for an unknown plan" do
      expect(BillingCalculator.new("nonsense").price).to eq(0)
    end
  end

  describe "#taxed_price" do
    it "applies the tax rate on top of the plan price" do
      expect(BillingCalculator.new("basic").taxed_price).to eq(10.99)
    end
  end
end
