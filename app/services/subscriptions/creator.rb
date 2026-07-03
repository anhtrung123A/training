module Subscriptions
  class Creator
    Result = Struct.new(:success?, :subscription, keyword_init: true)

    VALID_PLANS = Subscription::PLAN_PRICES.keys.freeze

    def initialize(user:, plan:, payment_processor: PaymentProcessor.new, activity_logger: ActivityLogger.new)
      @user = user
      @plan = plan
      @payment_processor = payment_processor
      @activity_logger = activity_logger
    end

    def call
      billing = BillingCalculator.new(@plan)
      subscription = create_trial_subscription(billing.price)
      order = create_pending_order(subscription, billing.taxed_price)

      charge_result = @payment_processor.charge(billing.taxed_price)

      if charge_result[:status] == "success"
        activate!(subscription, order, billing, charge_result)
        Result.new(success?: true, subscription: subscription)
      else
        order.update(status: "failed")
        Result.new(success?: false, subscription: nil)
      end
    end

    private

    def create_trial_subscription(price)
      @user.subscriptions.create!(
        plan: @plan,
        amount: price,
        status: "trial",
        start_date: Date.today,
        trial_end_date: Date.today + Subscription::TRIAL_PERIOD_DAYS,
        end_date: Date.today + Subscription::TRIAL_PERIOD_DAYS
      )
    end

    def create_pending_order(subscription, total)
      @user.orders.create!(subscription: subscription, status: "pending", total: total)
    end

    def activate!(subscription, order, billing, charge_result)
      order.update(status: "paid", payment_ref: charge_result[:transaction_id])
      subscription.update(status: "active")

      @user.invoices.create!(
        order: order,
        subtotal: billing.price,
        tax: billing.price * Subscription::TAX_RATE,
        total: billing.taxed_price,
        status: "paid",
        due_date: Date.today + Subscription::TRIAL_PERIOD_DAYS
      )

      UserMailer.payment_success(@user, subscription).deliver_now
      @activity_logger.log(@user.id, "subscribed to #{@plan} plan")
    end
  end
end
