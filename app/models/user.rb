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
require "open-uri"

class User < ApplicationRecord
  has_one_attached :avatar
  has_many :project_memberships, dependent: :destroy
  has_many :projects, through: :project_memberships
  has_many :owned_projects, class_name: "Project", foreign_key: :owner_id, dependent: :destroy, inverse_of: :owner
  has_many :tasks, foreign_key: :created_by_id, dependent: :destroy, inverse_of: :created_by
  has_many :comments, dependent: :destroy
  has_many :sent_invitations, class_name: "Invitation", foreign_key: :invited_by_id, dependent: :destroy,
    inverse_of: :invited_by

  validates :provider, presence: true
  validates :uid, presence: true
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true

  before_create -> { self.api_token = SecureRandom.urlsafe_base64(32) }

  def self.find_or_create_from_omniauth(auth)
    user = find_or_create_by(provider: auth.provider, uid: auth.uid) do |u|
      u.email = auth.info.email
      u.name = auth.info.name
      u.avatar_url = auth.info.image
    end
    user.fetch_avatar_from_google unless user.avatar.attached?
    user
  end

  def fetch_avatar_from_google
    return if avatar_url.blank?

    # rubocop:disable Security/Open
    io = URI.open(avatar_url)
    # rubocop:enable Security/Open
    avatar.attach(io: io, filename: "avatar_#{id}.jpg", content_type: "image/jpeg")
  rescue StandardError
    nil
  end
end
