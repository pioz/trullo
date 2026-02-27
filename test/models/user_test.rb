# == Schema Information
#
# Table name: users
#
#  id         :integer          not null, primary key
#  api_token  :string
#  avatar_url :string
#  email      :string           not null
#  name       :string           not null
#  provider   :string           not null
#  uid        :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_users_on_api_token         (api_token) UNIQUE
#  index_users_on_email             (email) UNIQUE
#  index_users_on_provider_and_uid  (provider,uid) UNIQUE
#
require "test_helper"

class UserTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
