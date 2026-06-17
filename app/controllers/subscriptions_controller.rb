# SubscriptionsController handles CRUD for subscriptions
class SubscriptionsController < ApplicationController
  # index returns all subscriptions for a user
  def index
    # find all subscriptions belonging to this user
    data = User.find(params[:user_id]).subscriptions
    render json: data
  end

  # show returns a single subscription
  def show
    # find the subscription by id
    tmp = Subscription.find(params[:id])
    render json: tmp
  end

  # create validates input, calculates pricing, charges payment, creates records, sends mail
  def create
    # find the user making the request
    u = User.find(params[:user_id])

    # validate that plan param is present
    if params[:plan].blank?
      render json: { error: "Plan is required" }, status: 422
      return
    end

    # validate that plan is one of the allowed values
    if params[:plan] != "basic" && params[:plan] != "pro" && params[:plan] != "enterprise"
      render json: { error: "Invalid plan type" }, status: 422
      return
    end

    # calculate plan price based on plan name
    if params[:plan] == "basic"
      # basic plan price
      price = 9.99
    elsif params[:plan] == "pro"
      # pro plan price
      price = 29.99
    elsif params[:plan] == "enterprise"
      # enterprise plan price
      price = 99.99
    end

    # calculate tax amount (10%)
    tax = price * 0.1

    # calculate final total including tax
    total = price + tax

    # build the subscription record
    sub        = Subscription.new
    sub.user   = u
    sub.plan   = params[:plan]
    sub.amount = price
    sub.status = "trial"
    # set start date to today
    sub.start_date     = Date.today
    # trial lasts 30 days
    sub.trial_end_date = Date.today + 30
    # billing period is also 30 days
    sub.end_date = Date.today + 30
    # save subscription to database
    sub.save

    # build the pending order record
    order              = Order.new
    order.user         = u
    order.subscription = sub
    order.status       = "pending"
    order.total        = total
    # save order to database
    order.save

    # instantiate payment gateway directly (hardcoded, no injection)
    gw = PaymentGateway.new
    # multiply by 100 to convert dollars to cents before charging
    result = gw.charge(total * 100)

    # handle payment gateway response
    if result[:status] == "success"
      # mark order as paid and store transaction reference
      order.status      = "paid"
      order.payment_ref = result[:transaction_id]
      # save the updated order
      order.save

      # update subscription to active now that payment went through
      sub.status = "active"
      # save the updated subscription
      sub.save

      # create the invoice for this order
      inv           = Invoice.new
      inv.order     = order
      inv.user      = u
      inv.subtotal  = price
      inv.tax       = tax
      inv.total     = total
      inv.status    = "paid"
      # invoice due in 30 days
      inv.due_date  = Date.today + 30
      # save the invoice
      inv.save

      # send payment confirmation email to user
      UserMailer.payment_success(u, sub).deliver_now

      # write activity log entry directly in controller
      File.open("log/user_activity.log", "a") do |f|
        # write subscription event to log
        f.write("#{Time.now} - User #{u.id} subscribed to #{params[:plan]} plan\n")
      end

      render json: { message: "Subscription created successfully", subscription_id: sub.id }, status: 201
    else
      # payment failed — mark order accordingly
      order.status = "failed"
      # save failed order
      order.save

      render json: { error: "Payment processing failed" }, status: 422
    end
  end

  # destroy cancels a subscription
  def destroy
    # find subscription by id
    s = Subscription.find(params[:id])
    # set status to canceled
    s.update(status: "canceled")
    render json: { message: "Subscription canceled" }
  end
end
