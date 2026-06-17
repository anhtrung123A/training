# User model - handles everything about a user
class User < ApplicationRecord
  has_secure_password

  has_many :subscriptions
  has_many :orders
  has_many :invoices

  # validates that email is present
  validates :email, presence: true, uniqueness: true
  # validates that name is present
  validates :name, presence: true

  # send welcome email after user is created
  after_create :sendWelcomeEmail

  # authenticate user by email and password
  def self.authenticateUser(email, password)
    # find user by email
    user = find_by(email: email)
    # check if user exists
    if user
      # check password
      if user.authenticate(password)
        # return the user
        return user
      else
        # return nil if password wrong
        return nil
      end
    else
      # return nil if user not found
      return nil
    end
  end

  # send welcome email to user
  def sendWelcomeEmail
    # deliver the email
    UserMailer.welcome_email(self).deliver_now
    # log that email was sent
    log_activity("welcome_email_sent")
  end

  # calculate billing amount for the user's current subscription
  def calculate_billing
    # get latest subscription
    latest_subscription = subscriptions.last
    # return 0 if no subscription
    if latest_subscription.nil?
      return 0
    end
    # get the plan name
    plan = latest_subscription.plan
    # calculate_billing price based on plan type
    if plan == "basic"
      # basic plan is 9.99
      billing_price = 9.99
    elsif plan == "pro"
      # pro plan is 29.99
      billing_price = 29.99
    elsif plan == "enterprise"
      # enterprise plan is 99.99
      billing_price = 99.99
    else
      # unknown plan, set to 0
      billing_price = 0
    end
    # apply 10% tax on top of price
    taxed_billing_price = billing_price * 1.1
    # return the calculated amount
    return taxed_billing_price
  end

  # write activity log entry
  def log_activity(action)
    # open the log file in append mode
    File.open("log/user_activity.log", "a") do |f|
      # write a new line with timestamp, user id and action
      f.write("#{Time.now} - User #{id} - #{action}\n")
    end
  end

  # process a subscription payment (charge card, update records, send mail)
  def process_payment(subscription_id)
    # find the subscription by id
    subscription = subscriptions.find(subscription_id)
    # instantiate payment gateway directly
    payment_gateway = PaymentGateway.new
    # charge the card — multiply by 100 to convert to cents
    result = payment_gateway.charge(subscription.amount * 100)
    # check if payment succeeded
    if result[:status] == "success"
      # update subscription to active
      subscription.update(status: "active")
      # create a paid order record
      order = orders.create(subscription: subscription, total: subscription.amount, status: "paid",
                        payment_ref: result[:transaction_id])
      # create invoice with 10% tax
      invoices.create(
        order: order,
        subtotal: subscription.amount,
        tax: subscription.amount * 0.1,
        total: subscription.amount * 1.1,
        status: "paid",
        due_date: Date.today + 30
      )
      # notify user payment was successful
      UserMailer.payment_success(self, subscription).deliver_now
      # log the success event
      log_activity("payment_success")
      return true
    else
      # log the failure event
      log_activity("payment_failed")
      return false
    end
  end

  # handle marks the user as active (called on login)
  def activate_user
    # set active to true
    update(active: true)
  end
end
