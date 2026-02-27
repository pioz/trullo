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
class Invitation < ApplicationRecord
  belongs_to :project
  belongs_to :invited_by, class_name: "User"

  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :token, presence: true, uniqueness: true

  before_validation :generate_token, on: :create

  def pending?
    accepted_at.nil?
  end

  def accept!(user)
    return false if user.email != email
    return false unless pending?

    transaction do
      project.project_memberships.find_or_create_by!(user: user)
      update!(accepted_at: Time.current)
    end
    true
  end

  private

  def generate_token
    self.token ||= SecureRandom.urlsafe_base64(32)
  end
end
