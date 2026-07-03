class BillingCalculator
  def initialize(plan)
    @plan = plan
  end

  def price
    Subscription::PLAN_PRICES.fetch(@plan, 0)
  end

  def taxed_price
    (price * (1 + Subscription::TAX_RATE)).round(2)
  end
end
