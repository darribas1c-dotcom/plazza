class Api::V1::Admin::UsersController < ApplicationController
  before_action :require_admin!

  def index
    users = User.order(:id).map do |u|
      {
        id: u.id,
        email: u.email,
        role: u.role_before_type_cast,
        created_at: u.created_at
      }
    end
    render json: users
  end

  def destroy
    user = User.find(params[:id])

    if user.id == current_user.id
      return render json: { error: "No puedes eliminarte a ti mismo" }, status: :forbidden
    end

    if user.role_before_type_cast == 2
      return render json: { error: "No puedes eliminar a un administrador" }, status: :forbidden
    end

    user.destroy
    render json: { message: "Usuario eliminado correctamente" }
  end

  private

  def require_admin!
    unless current_user&.admin?
      render json: { error: "No tienes permiso para realizar esta acción" }, status: :forbidden
    end
  end
end
