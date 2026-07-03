require "rails_helper"

RSpec.describe Subscriptions::PaymentService do
  let(:user) { create(:user) }
  let(:subscription) { create(:subscription, user: user, amount: 9.99, status: "trial") }
  let(:activity_logger) { instance_double(ActivityLogger, log: nil) }

  describe "#call" do
    context "when the charge succeeds" do
      let(:payment_processor) do
        instance_double(PaymentProcessor, charge: { status: "success", transaction_id: "TXN_1" })
      end

      it "activates the subscription, creates a paid order and invoice, and logs success" do
        service = described_class.new(subscription: subscription, payment_processor: payment_processor, activity_logger: activity_logger)

        expect(service.call).to eq(true)
        expect(subscription.reload.status).to eq("active")

        order = user.orders.last
        expect(order.status).to eq("paid")
        expect(order.payment_ref).to eq("TXN_1")

        invoice = user.invoices.last
        expect(invoice.status).to eq("paid")
        expect(invoice.total).to eq(subscription.amount * (1 + Subscription::TAX_RATE))

        expect(activity_logger).to have_received(:log).with(user.id, "payment_success")
      end
    end

    context "when the charge fails" do
      let(:payment_processor) { instance_double(PaymentProcessor, charge: { status: "failed" }) }

      it "leaves the subscription untouched and logs the failure" do
        service = described_class.new(subscription: subscription, payment_processor: payment_processor, activity_logger: activity_logger)

        expect(service.call).to eq(false)
        expect(subscription.reload.status).to eq("trial")
        expect(activity_logger).to have_received(:log).with(user.id, "payment_failed")
      end
    end
  end
end
