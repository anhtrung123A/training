# Seed data for Day 0 baseline app
puts "Seeding database..."

# create 3 users
u1 = User.create!(
  name: "Alice Nguyen",
  email: "alice@example.com",
  password: "password123",
  password_confirmation: "password123",
  role: "customer",
  active: true
)

u2 = User.create!(
  name: "Bob Tran",
  email: "bob@example.com",
  password: "password123",
  password_confirmation: "password123",
  role: "customer",
  active: true
)

u3 = User.create!(
  name: "Admin User",
  email: "admin@example.com",
  password: "adminpass",
  password_confirmation: "adminpass",
  role: "admin",
  active: true
)

# create subscriptions — bypass callbacks to avoid email delivery in seeds
sub1 = Subscription.create!(
  user: u1,
  plan: "basic",
  amount: 9.99,
  status: "active",
  start_date: Date.today - 15,
  trial_end_date: Date.today + 15,
  end_date: Date.today + 15,
  billing_cycle: 30
)

sub2 = Subscription.create!(
  user: u2,
  plan: "pro",
  amount: 29.99,
  status: "trial",
  start_date: Date.today,
  trial_end_date: Date.today + 30,
  end_date: Date.today + 30,
  billing_cycle: 30
)

# create orders for u1
order1 = Order.create!(
  user: u1,
  subscription: sub1,
  status: "paid",
  total: 10.99,
  payment_ref: "TXN_abc123def456"
)

# create invoice for u1's order
Invoice.create!(
  order: order1,
  user: u1,
  subtotal: 9.99,
  tax: 1.00,
  total: 10.99,
  status: "paid",
  due_date: Date.today + 15
)

puts "Done! Created #{User.count} users, #{Subscription.count} subscriptions, #{Order.count} orders, #{Invoice.count} invoices."
