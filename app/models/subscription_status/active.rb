module SubscriptionStatus
  class Active < Base
    def label
      return "Unknown" unless subscription.end_date.present?

      Date.today <= subscription.end_date ? "Active" : "Past Due"
    end
  end
end
