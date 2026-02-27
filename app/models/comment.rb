# == Schema Information
#
# Table name: comments
#
#  id         :integer          not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  task_id    :integer          not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_comments_on_task_id  (task_id)
#  index_comments_on_user_id  (user_id)
#
# Foreign Keys
#
#  task_id  (task_id => tasks.id)
#  user_id  (user_id => users.id)
#
class Comment < ApplicationRecord
  belongs_to :task
  belongs_to :user
  has_rich_text :body
  has_many_attached :attachments

  validates :body, presence: true

  broadcasts_refreshes_to :task
end
