class TasksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project
  before_action :set_task, only: %i[show edit update destroy move advance]

  def show
    authorize @task
    @comment = Comment.new
  end

  def new
    @task = @project.tasks.new
    authorize @task
  end

  def edit
    authorize @task
  end

  def create
    @task = @project.tasks.new(task_params)
    @task.created_by = current_user
    authorize @task

    if @task.save
      redirect_to @project, notice: "Task was successfully created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    authorize @task

    if @task.update(task_params)
      redirect_to project_task_path(@project, @task), notice: "Task was successfully updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize @task
    @task.destroy
    redirect_to @project, notice: "Task was successfully deleted."
  end

  def advance
    authorize @task

    statuses = Task.statuses.keys
    current_idx = statuses.index(@task.status)

    return redirect_to project_task_path(@project, @task), alert: "Task is already done." if current_idx.nil? || current_idx >= statuses.length - 1

    next_status = statuses[current_idx + 1]
    reposition_and_move(@task, next_status, Task.where(project: @project, status: next_status).count)
    Turbo::StreamsChannel.broadcast_refresh_to(@task)
    Turbo::StreamsChannel.broadcast_refresh_to(@project, request_id: Current.request_id)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace("task-#{@task.id}-header",
          partial: "tasks/task_header", locals: { task: @task, project: @project })
      end
      format.html { redirect_to project_task_path(@project, @task) }
    end
  end

  def move
    authorize @task

    new_status = params[:status]
    new_position = params[:position].to_i

    unless Task.statuses.key?(new_status)
      render json: { error: "Invalid status" }, status: :unprocessable_content
      return
    end

    old_status = @task.status
    reposition_and_move(@task, new_status, new_position)
    Turbo::StreamsChannel.broadcast_refresh_to(@project, request_id: Current.request_id)
    render_move_response(old_status, new_status)
  end

  private

  def reposition_and_move(task, new_status, new_position)
    Task.transaction do
      Task.where(project: @project, status: new_status).where.not(id: task.id).order(:position).
        each_with_index { |t, idx| t.update_columns(position: idx >= new_position ? idx + 1 : idx) }
      task.update_columns(status: Task.statuses[new_status], position: new_position)
    end
  end

  def render_move_response(old_status, new_status)
    respond_to do |format|
      format.turbo_stream do
        streams = [old_status, new_status].map do |s|
          turbo_stream.replace("column-#{s}", partial: "projects/column",
            locals: { project: @project, status: s, tasks: @project.tasks.where(status: s) })
        end
        render turbo_stream: streams
      end
      format.json { head :ok }
    end
  end

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_task
    @task = @project.tasks.find(params[:id])
  end

  def task_params
    params.expect(task: [:title, :description, :assignee_id, { labels: [] }])
  end
end
