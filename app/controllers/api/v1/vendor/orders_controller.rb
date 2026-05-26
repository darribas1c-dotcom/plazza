class Api::V1::Vendor::OrdersController < ApplicationController
  before_action :require_vendor_or_admin!

  def index
    vendor_product_ids = current_user.products.pluck(:id)

    order_ids = OrderItem
      .where(product_id: vendor_product_ids)
      .pluck(:order_id)
      .uniq

    orders = Order
      .where(id: order_ids)
      .where.not(status: :pending)
      .includes(:order_items, :user, :order_vendor_statuses, order_items: :product)
      .order(created_at: :desc)

    render json: orders.map { |o| vendor_order_json(o, vendor_product_ids) }
  end

  def update
    vendor_product_ids = current_user.products.pluck(:id)
    order_ids = OrderItem.where(product_id: vendor_product_ids).pluck(:order_id).uniq
    order = Order.where(id: order_ids).includes(:order_vendor_statuses).find(params[:id])

    new_status = params[:status]
    unless %w[shipped delivered].include?(new_status)
      return render json: { error: "Estado no válido. Solo shipped o delivered" }, status: :unprocessable_entity
    end

    vendor_status = order.order_vendor_statuses.find { |s| s.vendor_id == current_user.id }

    unless vendor_status
      return render json: { error: "No se encontró el estado de envío para este pedido" }, status: :not_found
    end

    if new_status == 'shipped' && !vendor_status.paid?
      return render json: { error: "Solo se pueden enviar pedidos pagados" }, status: :unprocessable_entity
    end

    if new_status == 'delivered' && !vendor_status.shipped?
      return render json: { error: "Solo se pueden marcar como entregados pedidos enviados" }, status: :unprocessable_entity
    end

    vendor_status.update!(status: new_status)
    render json: { id: order.id, vendor_id: current_user.id, status: vendor_status.status }
  end

  private

  def require_vendor_or_admin!
    unless current_user&.seller? || current_user&.admin?
      render json: { error: "No tienes permiso para realizar esta acción" }, status: :forbidden
    end
  end

  def vendor_order_json(order, vendor_product_ids)
    vendor_items = order.order_items.select { |i| vendor_product_ids.include?(i.product_id) }
    vendor_status = order.order_vendor_statuses.find { |s| s.vendor_id == current_user.id }
    {
      id: order.id,
      status: vendor_status&.status || order.status,
      total_price: order.total_price,
      address: order.address,
      created_at: order.created_at,
      buyer_email: order.user&.email,
      items: vendor_items.map do |item|
        {
          id: item.id,
          product_id: item.product_id,
          quantity: item.quantity,
          unit_price: item.unit_price
        }
      end
    }
  end
end
