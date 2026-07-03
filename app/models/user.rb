class User < ApplicationRecord
  has_secure_password

  has_many :subscriptions
  has_many :orders
  has_many :invoices

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true

  after_create :send_welcome_email

  def self.authenticate(email, password)
    UserAuthenticator.new(email, password).call
  end

  def send_welcome_email
    UserMailer.welcome_email(self).deliver_now
    ActivityLogger.new.log(id, "welcome_email_sent")
  end

  def calculate_billing
    latest_subscription = subscriptions.last
    return 0 unless latest_subscription

    BillingCalculator.new(latest_subscription.plan).taxed_price
  end

  def process_payment(subscription_id)
    subscription = subscriptions.find(subscription_id)
    Subscriptions::PaymentService.new(subscription: subscription).call
  end

  def activate_user
    update(active: true)
  end
end
