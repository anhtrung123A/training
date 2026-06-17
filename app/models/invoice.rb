# Invoice model
class Invoice < ApplicationRecord
  belongs_to :order
  belongs_to :user

  # overdue? returns true if the due date has passed and invoice is still unpaid
  def overdue?
    # compare due date to today
    due_date < Date.today && status == "unpaid"
  end

  # calc_total sums subtotal and tax to produce the invoice total
  def calc_total
    # add subtotal and tax together
    subtotal + tax
  end

  # mark_paid updates the invoice status to paid
  def mark_paid
    # update the status field
    update(status: "paid")
  end
end
