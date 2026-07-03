require "rails_helper"

RSpec.describe ActivityLogger do
  describe "#log" do
    it "appends a timestamped line with the user id and message" do
      written = nil
      file = instance_double(File)
      allow(File).to receive(:open).with(ActivityLogger::LOG_PATH, "a").and_yield(file)
      allow(file).to receive(:write) { |line| written = line }

      described_class.new.log(42, "payment_success")

      expect(written).to include("User 42", "payment_success")
    end
  end
end
