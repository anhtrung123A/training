require "rails_helper"

RSpec.describe Subscriptions::Creator do
  let(:user) { create(:user) }
  let(:activity_logger) { instance_double(ActivityLogger, log: nil) }

  describe "#call" do
    context "when the charge succeeds" do
      let(:payment_processor) do
        instance_double(PaymentProcessor, charge: { status: "success", transaction_id: "TXN_1" })
      end

      it "creates an active subscription with a paid order and invoice" do
        creator = described_class.new(user: user, plan: "pro", payment_processor: payment_processor, activity_logger: activity_logger)

        result = creator.call

        expect(result.success?).to eq(true)
        expect(result.subscription.plan).to eq("pro")
        expect(result.subscription.status).to eq("active")

        order = user.orders.last
        expect(order.status).to eq("paid")

        invoice = user.invoices.last
        expect(invoice.status).to eq("paid")
        expect(invoice.total).to eq(BillingCalculator.new("pro").taxed_price)

        expect(activity_logger).to have_received(:log).with(user.id, "subscribed to pro plan")
      end
    end

    context "when the charge fails" do
      let(:payment_processor) { instance_double(PaymentProcessor, charge: { status: "failed" }) }

      it "marks the order failed and reports no success" do
        creator = described_class.new(user: user, plan: "basic", payment_processor: payment_processor, activity_logger: activity_logger)

        result = creator.call

        expect(result.success?).to eq(false)
        expect(user.orders.last.status).to eq("failed")
      end
    end
  end

  describe "::VALID_PLANS" do
    it "matches the known plan prices" do
      expect(described_class::VALID_PLANS).to match_array(%w[basic pro enterprise])
    end
  end
end
