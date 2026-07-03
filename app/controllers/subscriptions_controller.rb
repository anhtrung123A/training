class SubscriptionsController < ApplicationController
  def index
    subscriptions = User.find(params[:user_id]).subscriptions
    render json: subscriptions
  end

  def show
    subscription = Subscription.find(params[:id])
    render json: subscription
  end

  def create
    user = User.find(params[:user_id])

    return render_error("Plan is required") if params[:plan].blank?
    return render_error("Invalid plan type") unless Subscriptions::Creator::VALID_PLANS.include?(params[:plan])

    result = Subscriptions::Creator.new(user: user, plan: params[:plan]).call

    if result.success?
      render json: { message: "Subscription created successfully", subscription_id: result.subscription.id }, status: :created
    else
      render_error("Payment processing failed")
    end
  end

  def destroy
    subscription = Subscription.find(params[:id])
    subscription.update(status: "canceled")
    render json: { message: "Subscription canceled" }
  end

  private

  def render_error(message)
    render json: { error: message }, status: :unprocessable_entity
  end
end
