class Api::V1::ProjectsController < BaseController
  def index
    projects = Project.all.map do |p|
      { id: p.id, name: p.name, description: p.description }
    end
    render json: projects
  end
end
