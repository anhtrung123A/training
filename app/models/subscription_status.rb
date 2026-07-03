module SubscriptionStatus
  CLASS_NAMES = {
    "trial" => "SubscriptionStatus::Trial",
    "active" => "SubscriptionStatus::Active",
    "past_due" => "SubscriptionStatus::PastDue",
    "canceled" => "SubscriptionStatus::Canceled",
    "suspended" => "SubscriptionStatus::Suspended"
  }.freeze

  def self.for(subscription)
    CLASS_NAMES.fetch(subscription.status, "SubscriptionStatus::Unknown").constantize.new(subscription)
  end
end
