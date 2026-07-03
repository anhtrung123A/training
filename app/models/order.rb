class Order < ApplicationRecord
  belongs_to :user
  belongs_to :subscription
  has_one :invoice

  def taxed_total
    total * (1 + Subscription::TAX_RATE)
  end

  def order_info_hash
    { id: id, status: status, total: total, created_at: created_at }
  end
end
