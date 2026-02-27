class AddApiTokenToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :api_token, :string
    add_index  :users, :api_token, unique: true

    # Generate tokens for existing users
    User.find_each do |user|
      user.update_columns(api_token: SecureRandom.urlsafe_base64(32))
    end
  end
end
