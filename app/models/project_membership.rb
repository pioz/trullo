# == Schema Information
#
# Table name: project_memberships
#
#  id         :integer          not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  project_id :integer          not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_project_memberships_on_project_id              (project_id)
#  index_project_memberships_on_user_id                 (user_id)
#  index_project_memberships_on_user_id_and_project_id  (user_id,project_id) UNIQUE
#
# Foreign Keys
#
#  project_id  (project_id => projects.id)
#  user_id     (user_id => users.id)
#
class ProjectMembership < ApplicationRecord
  belongs_to :user
  belongs_to :project

  validates :user_id, uniqueness: { scope: :project_id }
end
