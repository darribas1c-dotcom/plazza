class Users::SessionsController < Devise::SessionsController
  respond_to :json

  private

  def respond_with(resource, _opts = {})
    render json: {
      message: "Sesión iniciada correctamente",
      user: {
        id: resource.id,
        email: resource.email,
        role: resource.role_before_type_cast
      }
    }, status: :ok
  end

  def respond_to_on_destroy
    render json: { message: "Sesión cerrada correctamente" }, status: :ok
  end
end