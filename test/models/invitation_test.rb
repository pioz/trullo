# == Schema Information
#
# Table name: invitations
#
#  id            :integer          not null, primary key
#  accepted_at   :datetime
#  email         :string           not null
#  token         :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  invited_by_id :integer          not null
#  project_id    :integer          not null
#
# Indexes
#
#  index_invitations_on_invited_by_id  (invited_by_id)
#  index_invitations_on_project_id     (project_id)
#  index_invitations_on_token          (token) UNIQUE
#
# Foreign Keys
#
#  invited_by_id  (invited_by_id => users.id)
#  project_id     (project_id => projects.id)
#
require "test_helper"

class InvitationTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
