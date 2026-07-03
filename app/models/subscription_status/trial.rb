module SubscriptionStatus
  class Trial < Base
    def label
      return "Unknown" unless subscription.trial_end_date.present?

      Date.today <= subscription.trial_end_date ? "In Trial" : "Unknown"
    end
  end
end
