module SubscriptionStatus
  class Base
    def initialize(subscription)
      @subscription = subscription
    end

    def label
      raise NotImplementedError
    end

    private

    attr_reader :subscription
  end
end
