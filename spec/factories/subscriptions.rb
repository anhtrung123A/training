FactoryBot.define do
  factory :subscription do
    user
    plan { "basic" }
    amount { 9.99 }
    status { "trial" }
    start_date { Date.today }
    trial_end_date { Date.today + 30 }
    end_date { Date.today + 30 }
    billing_cycle { 30 }
  end
end
