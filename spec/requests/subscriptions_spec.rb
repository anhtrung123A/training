require "rails_helper"

RSpec.describe "Subscriptions", type: :request do
  let(:user) { create(:user) }

  describe "GET /users/:user_id/subscriptions" do
    it "lists the user's subscriptions" do
      create(:subscription, user: user)
      get user_subscriptions_path(user)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body).size).to eq(1)
    end
  end

  describe "GET /subscriptions/:id" do
    it "returns the subscription" do
      subscription = create(:subscription, user: user)
      get subscription_path(subscription)
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["id"]).to eq(subscription.id)
    end
  end

  describe "POST /users/:user_id/subscriptions" do
    it "returns 422 when plan is missing" do
      post user_subscriptions_path(user)
      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["error"]).to eq("Plan is required")
    end

    it "returns 422 for an invalid plan" do
      post user_subscriptions_path(user), params: { plan: "gold" }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["error"]).to eq("Invalid plan type")
    end

    it "creates an active subscription for a valid plan" do
      post user_subscriptions_path(user), params: { plan: "basic" }
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["message"]).to eq("Subscription created successfully")
      expect(Subscription.find(body["subscription_id"]).status).to eq("active")
    end
  end

  describe "DELETE /subscriptions/:id" do
    it "cancels the subscription" do
      subscription = create(:subscription, user: user, status: "active")
      delete subscription_path(subscription)
      expect(response).to have_http_status(:ok)
      expect(subscription.reload.status).to eq("canceled")
    end
  end
end
