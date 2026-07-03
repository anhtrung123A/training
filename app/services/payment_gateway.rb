# Mock payment gateway — does not call any real API
class PaymentGateway
  def initialize
    @api_key = "sk_test_fake_key_123"
    @endpoint = "https://fake-payment-gateway.example.com/api/v1"
  end

  def charge(amount_in_cents)
    if amount_in_cents > 0
      { status: "success", transaction_id: "TXN_#{SecureRandom.hex(8)}", amount: amount_in_cents }
    else
      { status: "failed", error: "Invalid amount" }
    end
  end

  def refund(transaction_id)
    { status: "success", refund_id: "REF_#{SecureRandom.hex(8)}" }
  end
end
