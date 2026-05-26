class Users::RegistrationsController < Devise::RegistrationsController
  respond_to :json

  # Override create to skip session-based sign_in (API-only app has no session store)
  def create
    build_resource(sign_up_params)
    resource.save
    respond_with(resource)
  end

  private

  def sign_up_params
    params.require(:user).permit(:email, :password, :password_confirmation, :role)
  end

  def respond_with(resource, _opts = {})
    if resource.persisted?
      render json: {
        message: "Usuario registrado correctamente",
        user: {
          id: resource.id,
          email: resource.email,
          role: resource.role_before_type_cast
        }
      }, status: :created
    else
      render json: { errors: resource.errors.full_messages }, status: :unprocessable_entity
    end
  end
end
