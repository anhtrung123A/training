module Subscriptions
  class PaymentService
    def initialize(subscription:, payment_processor: PaymentProcessor.new, activity_logger: ActivityLogger.new)
      @subscription = subscription
      @payment_processor = payment_processor
      @activity_logger = activity_logger
    end

    def call
      result = @payment_processor.charge(subscription.amount)

      if result[:status] == "success"
        handle_success(result)
        true
      else
        handle_failure
        false
      end
    end

    private

    attr_reader :subscription

    def user
      subscription.user
    end

    def handle_success(result)
      subscription.update(status: "active")

      order = user.orders.create(
        subscription: subscription,
        total: subscription.amount,
        status: "paid",
        payment_ref: result[:transaction_id]
      )

      user.invoices.create(
        order: order,
        subtotal: subscription.amount,
        tax: subscription.amount * Subscription::TAX_RATE,
        total: subscription.amount * (1 + Subscription::TAX_RATE),
        status: "paid",
        due_date: Date.today + Subscription::TRIAL_PERIOD_DAYS
      )

      UserMailer.payment_success(user, subscription).deliver_now
      @activity_logger.log(user.id, "payment_success")
    end

    def handle_failure
      @activity_logger.log(user.id, "payment_failed")
    end
  end
end
