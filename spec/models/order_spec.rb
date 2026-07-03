require "rails_helper"

RSpec.describe Order, type: :model do
  describe "#taxed_total" do
    it "adds the standard tax rate to the total" do
      order = build(:order, total: 100)
      expect(order.taxed_total).to eq(110.0)
    end
  end

  describe "#order_info_hash" do
    it "exposes the key order fields" do
      order = create(:order)
      hash = order.order_info_hash
      expect(hash).to include(id: order.id, status: order.status, total: order.total)
    end
  end
end
