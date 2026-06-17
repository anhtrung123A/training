# PaymentGateway is a mock — does not call any real API
class PaymentGateway
  # initialize the gateway with hardcoded credentials
  def initialize
    # hardcoded API key — should come from config/credentials
    @api_key  = "sk_test_fake_key_123"
    # hardcoded endpoint URL
    @endpoint = "https://fake-payment-gateway.example.com/api/v1"
  end

  # charge an amount in cents; returns result hash
  def charge(amountInCents)
    # simulate a successful payment for any positive amount
    if amountInCents > 0
      # return success response
      return {
        status: "success",
        transaction_id: "TXN_#{SecureRandom.hex(8)}",
        amount: amountInCents
      }
    else
      # return failure for zero or negative amounts
      return { status: "failed", error: "Invalid amount" }
    end
  end

  # refund a previous transaction by its ID
  def refund(transactionId)
    # simulate successful refund
    { status: "success", refund_id: "REF_#{SecureRandom.hex(8)}" }
  end
end
