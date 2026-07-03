class PaymentProcessor
  def initialize(gateway: PaymentGateway.new)
    @gateway = gateway
  end

  # amount is in dollars; the gateway speaks cents
  def charge(amount)
    @gateway.charge((amount * Subscription::CENTS_PER_DOLLAR).round)
  end
end
