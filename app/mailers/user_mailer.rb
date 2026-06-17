# UserMailer sends transactional emails to users
class UserMailer < ApplicationMailer
  # welcome_email sends an onboarding email after registration
  def welcome_email(user)
    # assign user for template access
    @user = user
    # send to the user's email address
    mail(to: @user.email, subject: "Welcome to SubscriptionApp!")
  end

  # payment_success notifies the user that their payment was processed
  def payment_success(user, subscription)
    # assign variables for template
    @user         = user
    @subscription = subscription
    # send payment confirmation
    mail(to: @user.email, subject: "Payment Successful - #{subscription.plan} plan activated")
  end

  # payment_failed alerts the user that their payment did not go through
  def payment_failed(user)
    # assign user for template
    @user = user
    # notify user of failure
    mail(to: @user.email, subject: "Payment Failed - Action Required")
  end
end
