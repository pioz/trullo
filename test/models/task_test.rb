# == Schema Information
#
# Table name: tasks
#
#  id            :integer          not null, primary key
#  labels        :json
#  position      :integer          default(0), not null
#  status        :integer          default("todo"), not null
#  title         :string           not null
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  created_by_id :integer          not null
#  project_id    :integer          not null
#
# Indexes
#
#  index_tasks_on_created_by_id          (created_by_id)
#  index_tasks_on_project_id             (project_id)
#  index_tasks_on_project_id_and_status  (project_id,status)
#
# Foreign Keys
#
#  created_by_id  (created_by_id => users.id)
#  project_id     (project_id => projects.id)
#
require "test_helper"

class TaskTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
