require "rails_helper"

RSpec.describe PaymentProcessor do
  describe "#charge" do
    it "converts the dollar amount to cents before charging the gateway" do
      gateway = instance_double(PaymentGateway)
      allow(gateway).to receive(:charge).with(999).and_return({ status: "success" })

      processor = PaymentProcessor.new(gateway: gateway)
      result = processor.charge(9.99)

      expect(gateway).to have_received(:charge).with(999)
      expect(result).to eq({ status: "success" })
    end

    it "defaults to a real PaymentGateway when none is injected" do
      processor = PaymentProcessor.new
      result = processor.charge(9.99)
      expect(result[:status]).to eq("success")
    end
  end
end
