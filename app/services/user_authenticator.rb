class UserAuthenticator
  def initialize(email, password)
    @email = email
    @password = password
  end

  def call
    user = User.find_by(email: @email)
    return nil unless user

    user.authenticate(@password) ? user : nil
  end
end
