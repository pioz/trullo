class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_project
  before_action :set_task

  def create
    @comment = @task.comments.new(comment_params)
    @comment.user = current_user
    authorize @comment

    if @comment.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to project_task_path(@project, @task), notice: "Comment added." }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          locals = { project: @project, task: @task, comment: @comment }
          render turbo_stream: turbo_stream.replace("new_comment", partial: "comments/form", locals: locals)
        end
        format.html { redirect_to project_task_path(@project, @task), alert: "Could not add comment." }
      end
    end
  end

  def destroy
    @comment = @task.comments.find(params[:id])
    authorize @comment
    @comment.destroy

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to project_task_path(@project, @task), notice: "Comment deleted." }
    end
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_task
    @task = @project.tasks.find(params[:task_id])
  end

  def comment_params
    params.expect(comment: [:body, { attachments: [] }])
  end
end
