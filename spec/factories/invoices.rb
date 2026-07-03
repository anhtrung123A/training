FactoryBot.define do
  factory :invoice do
    order
    user
    subtotal { 9.99 }
    tax { 1.00 }
    total { 10.99 }
    status { "unpaid" }
    due_date { Date.today + 30 }
  end
end
