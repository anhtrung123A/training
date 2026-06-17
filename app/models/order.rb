# Order model
class Order < ApplicationRecord
  belongs_to :user
  belongs_to :subscription
  has_one :invoice

  # calc returns the order total including 10% tax
  def calc
    # add 10 percent tax to total
    total * 1.1
  end

  # data returns a hash of key order fields
  def data
    # build and return order info hash
    { id: id, status: status, total: total, created_at: created_at }
  end
end
