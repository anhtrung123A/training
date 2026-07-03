FactoryBot.define do
  factory :order do
    user
    subscription
    status { "pending" }
    total { 10.99 }
  end
end
