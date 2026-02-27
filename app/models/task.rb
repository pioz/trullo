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
class Task < ApplicationRecord
  belongs_to :project
  belongs_to :created_by, class_name: "User"
  belongs_to :assignee, class_name: "User", optional: true
  has_many :comments, dependent: :destroy
  has_rich_text :description
  has_many_attached :attachments

  LABELS = %w[bug feature performance refactor sentry].freeze

  enum :status, { todo: 0, in_progress: 1, done: 2 }

  broadcasts_refreshes
  broadcasts_refreshes_to :project

  before_save -> { self.labels = Array(labels).compact_blank }

  validates :title, presence: true
  validate :status_can_only_advance, on: :update

  default_scope -> { order(:position, :created_at) }

  before_create :set_position

  private

  def status_can_only_advance
    return unless status_changed?

    old_index = Task.statuses[status_was]
    new_index = Task.statuses[status]
    return if new_index > old_index

    errors.add(:status, "can only advance forward (todo -> in_progress -> done)")
  end

  def set_position
    max_position = Task.where(project_id: project_id, status: status).maximum(:position) || -1
    self.position = max_position + 1
  end
end
