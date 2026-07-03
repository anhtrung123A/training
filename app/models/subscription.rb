class Subscription < ApplicationRecord
  PLAN_PRICES = { "basic" => 9.99, "pro" => 29.99, "enterprise" => 99.99 }.freeze
  TAX_RATE = 0.10
  TRIAL_PERIOD_DAYS = 30
  CENTS_PER_DOLLAR = 100

  belongs_to :user
  has_many :orders
  has_many :invoices, through: :orders

  def status_label
    SubscriptionStatus.for(self).label
  end

  def renew_payment
    user.process_payment(id)
  end

  def amount_in_cents
    amount * CENTS_PER_DOLLAR
  end

  def in_trial?
    Date.today <= trial_end_date
  end

  def days_remaining
    (end_date - Date.today).to_i
  end
end
