require "rails_helper"

RSpec.describe Invoice, type: :model do
  describe "#overdue?" do
    it "is true when unpaid and past the due date" do
      invoice = build(:invoice, status: "unpaid", due_date: Date.today - 1)
      expect(invoice.overdue?).to eq(true)
    end

    it "is false when paid, even if past the due date" do
      invoice = build(:invoice, status: "paid", due_date: Date.today - 1)
      expect(invoice.overdue?).to eq(false)
    end

    it "is false when not yet past the due date" do
      invoice = build(:invoice, status: "unpaid", due_date: Date.today + 1)
      expect(invoice.overdue?).to eq(false)
    end
  end

  describe "#calc_total" do
    it "sums subtotal and tax" do
      invoice = build(:invoice, subtotal: 9.99, tax: 1.00)
      expect(invoice.calc_total).to eq(10.99)
    end
  end

  describe "#mark_paid" do
    it "updates the status to paid" do
      invoice = create(:invoice, status: "unpaid")
      invoice.mark_paid
      expect(invoice.reload.status).to eq("paid")
    end
  end
end
