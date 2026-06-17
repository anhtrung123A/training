# Subscription model
class Subscription < ApplicationRecord
  belongs_to :user
  has_many :orders
  has_many :invoices, through: :orders

  # get a human-readable label for the current subscription status
  def getStatusLabel
    # check if we are within trial period
    if trial_end_date.present? && Date.today <= trial_end_date && status == "trial"
      # still in trial
      return "In Trial"
    elsif status == "active" && end_date.present? && Date.today <= end_date
      # subscription is active and not expired
      return "Active"
    elsif status == "active" && end_date.present? && Date.today > end_date
      # end date has passed — account is past due
      return "Past Due"
    elsif status == "past_due"
      # explicitly marked past due
      return "Past Due"
    elsif status == "canceled"
      # subscription was canceled
      return "Canceled"
    elsif status == "suspended"
      # subscription suspended due to repeated failures
      return "Suspended"
    else
      # fallback for unknown status
      return "Unknown"
    end
  end

  # doStuff triggers renewal payment for this subscription
  def doStuff
    # get the owner of the subscription
    u = user
    # delegate payment processing to user
    u.process_it(id)
  end

  # return amount converted to cents for payment gateway
  def amount_in_cents
    # multiply dollars by 100 to get cents
    amount * 100
  end

  # check whether the subscription is currently in its trial window
  def in_trial?
    # compare today's date to trial end date
    Date.today <= trial_end_date
  end

  # return the number of days remaining until the subscription expires
  def days_remaining
    # subtract today from end date to get remaining days
    (end_date - Date.today).to_i
  end
end
