class TaskPolicy < ApplicationPolicy
  def show?
    member?
  end

  def create?
    member?
  end

  def update?
    creator?
  end

  def destroy?
    creator?
  end

  def move?
    member?
  end

  def advance?
    member?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:project).joins("INNER JOIN project_memberships ON project_memberships.project_id = projects.id").
        where(project_memberships: { user_id: user.id })
    end
  end

  private

  def member?
    user.present? && record.project.member?(user)
  end

  def creator?
    user.present? && record.created_by == user
  end
end
