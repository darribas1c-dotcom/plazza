class Api::V1::Admin::ProductsController < ApplicationController
  before_action :require_admin!

  def index
    products = Product.includes(:category, :user).order(:id).map do |p|
      {
        id: p.id,
        name: p.name,
        price: p.price,
        stock: p.stock,
        active: p.active,
        category_id: p.category_id,
        category_name: p.category&.name,
        user_id: p.user_id,
        vendor_email: p.user&.email
      }
    end
    render json: products
  end

  def update
    product = Product.find(params[:id])
    if product.update(product_params)
      render json: { id: product.id, active: product.active }
    else
      render json: { errors: product.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def require_admin!
    unless current_user&.admin?
      render json: { error: "No tienes permiso para realizar esta acción" }, status: :forbidden
    end
  end

  def product_params
    params.require(:product).permit(:active)
  end
end
