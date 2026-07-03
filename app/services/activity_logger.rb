class ActivityLogger
  LOG_PATH = Rails.root.join("log", "user_activity.log")

  def log(user_id, message)
    File.open(LOG_PATH, "a") do |f|
      f.write("#{Time.now} - User #{user_id} - #{message}\n")
    end
  end
end
