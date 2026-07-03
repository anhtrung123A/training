class UserMailer < ApplicationMailer
  def welcome_email(user)
    @user = user
    mail(to: @user.email, subject: "Welcome to SubscriptionApp!")
  end

  def payment_success(user, subscription)
    @user = user
    @subscription = subscription
    mail(to: @user.email, subject: "Payment Successful - #{subscription.plan} plan activated")
  end

  def payment_failed(user)
    @user = user
    mail(to: @user.email, subject: "Payment Failed - Action Required")
  end
end
