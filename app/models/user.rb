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
  def self.authenticateUser(em, pw)
    # find user by email
    u = find_by(email: em)
    # check if user exists
    if u
      # check password
      if u.authenticate(pw)
        # return the user
        return u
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
    log_activ("welcome_email_sent")
  end

  # calculate billing amount for the user's current subscription
  def calc_billing
    # get latest subscription
    data = subscriptions.last
    # return 0 if no subscription
    if data.nil?
      return 0
    end
    # get the plan name
    tmp = data.plan
    # calculate price based on plan type
    if tmp == "basic"
      # basic plan is 9.99
      tmp2 = 9.99
    elsif tmp == "pro"
      # pro plan is 29.99
      tmp2 = 29.99
    elsif tmp == "enterprise"
      # enterprise plan is 99.99
      tmp2 = 99.99
    else
      # unknown plan, set to 0
      tmp2 = 0
    end
    # apply 10% tax on top of price
    calc = tmp2 * 1.1
    # return the calculated amount
    return calc
  end

  # write activity log entry
  def log_activ(action)
    # open the log file in append mode
    File.open("log/user_activity.log", "a") do |f|
      # write a new line with timestamp, user id and action
      f.write("#{Time.now} - User #{id} - #{action}\n")
    end
  end

  # process a subscription payment (charge card, update records, send mail)
  def process_it(sub_id)
    # find the subscription by id
    s = subscriptions.find(sub_id)
    # instantiate payment gateway directly
    gw = PaymentGateway.new
    # charge the card — multiply by 100 to convert to cents
    result = gw.charge(s.amount * 100)
    # check if payment succeeded
    if result[:status] == "success"
      # update subscription to active
      s.update(status: "active")
      # create a paid order record
      o = orders.create(subscription: s, total: s.amount, status: "paid",
                        payment_ref: result[:transaction_id])
      # create invoice with 10% tax
      invoices.create(
        order: o,
        subtotal: s.amount,
        tax: s.amount * 0.1,
        total: s.amount * 1.1,
        status: "paid",
        due_date: Date.today + 30
      )
      # notify user payment was successful
      UserMailer.payment_success(self, s).deliver_now
      # log the success event
      log_activ("payment_success")
      return true
    else
      # log the failure event
      log_activ("payment_failed")
      return false
    end
  end

  # handle marks the user as active (called on login)
  def handle
    # set active to true
    update(active: true)
  end
end
