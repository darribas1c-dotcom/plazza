class Api::V1::Vendor::ReturnsController < ApplicationController
  before_action :require_vendor_or_admin!

  def index
    # Find returns for orders that contain this vendor's products
    vendor_product_ids = current_user.products.pluck(:id)

    order_ids = OrderItem
      .where(product_id: vendor_product_ids)
      .pluck(:order_id)
      .uniq

    returns = OrderReturn
      .where(order_id: order_ids)
      .includes(order: { order_items: :product }, user: {})
      .order(created_at: :desc)

    render json: returns.map { |r| vendor_return_json(r) }
  end

  def update
    vendor_product_ids = current_user.products.pluck(:id)
    order_ids = OrderItem.where(product_id: vendor_product_ids).pluck(:order_id).uniq

    order_return = OrderReturn.where(order_id: order_ids).find(params[:id])

    unless %w[approved rejected].include?(params[:status])
      return render json: { error: "Estado no válido" }, status: :unprocessable_entity
    end

    order_return.update!(status: params[:status])
    render json: { id: order_return.id, status: order_return.status }
  end

  private

  def require_vendor_or_admin!
    unless current_user&.seller? || current_user&.admin?
      render json: { error: "No tienes permiso para realizar esta acción" }, status: :forbidden
    end
  end

  def vendor_return_json(r)
    {
      id: r.id,
      order_id: r.order_id,
      buyer_email: r.user&.email,
      reason: r.reason,
      description: r.description,
      status: r.status,
      created_at: r.created_at,
      order_total: r.order&.total_price,
      items: r.order&.order_items&.map do |item|
        { product_id: item.product_id, product_name: item.product&.name, quantity: item.quantity }
      end
    }
  end
end
