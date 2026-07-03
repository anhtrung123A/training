class Invoice < ApplicationRecord
  belongs_to :order
  belongs_to :user

  def overdue?
    due_date < Date.today && status == "unpaid"
  end

  def calc_total
    subtotal + tax
  end

  def mark_paid
    update(status: "paid")
  end
end
