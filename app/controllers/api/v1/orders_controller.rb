class Api::V1::OrdersController < ApplicationController
  before_action :set_order, only: [:show, :cancel]

  def index
    @orders = current_user.orders
      .includes(:order_return, :order_vendor_statuses, order_items: :product)
      .order(created_at: :desc)
    render json: @orders.map { |o| order_json(o) }, status: :ok
  end

  def show
    render json: order_json(@order), status: :ok
  end

  def create
    cart = current_user.cart

    if cart.nil? || cart.cart_items.empty?
      return render json: { error: "El carrito está vacío" }, status: :unprocessable_entity
    end

    order = current_user.orders.build(
      total_price: cart.total,
      address: params[:address],
      status: :pending
    )

    cart.cart_items.each do |item|
      order.order_items.build(
        product: item.product,
        quantity: item.quantity,
        unit_price: item.product.price
      )
    end

    if order.save
      cart.cart_items.destroy_all
      render json: order_json(order), status: :created
    else
      render json: { errors: order.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def pay
    order = current_user.orders.includes(order_items: :product).find(params[:id])

    unless order.pending?
      return render json: { error: "Este pedido no se puede pagar" }, status: :unprocessable_entity
    end

    ActiveRecord::Base.transaction do
      order.update!(status: :paid)
      vendor_ids = order.order_items.map { |i| i.product&.user_id }.compact.uniq
      vendor_ids.each do |vid|
        order.order_vendor_statuses.find_or_create_by!(vendor_id: vid) do |s|
          s.status = :paid
        end
      end
    end

    order.reload
    render json: { message: "Pago realizado correctamente", order: order_json(order) }, status: :ok
  end

  def cancel
    if @order.pending?
      @order.update(status: :failed)
      render json: { message: "Pedido cancelado", order: order_json(@order) }, status: :ok
    else
      render json: { error: "Este pedido no se puede cancelar" }, status: :unprocessable_entity
    end
  end

  private

  def set_order
    @order = current_user.orders.includes(:order_return, :order_vendor_statuses, order_items: :product).find(params[:id])
  end

  def item_json(item)
    {
      id: item.id,
      product_id: item.product_id,
      quantity: item.quantity,
      unit_price: item.unit_price
    }
  end

  def order_json(order)
    base = {
      id: order.id,
      status: order.status,
      total_price: order.total_price,
      address: order.address,
      created_at: order.created_at,
      has_return: order.order_return.present?,
      return_status: order.order_return&.status,
    }

    if order.pending? || order.failed?
      base.merge(items: order.order_items.map { |i| item_json(i) })
    else
      items_by_vendor = order.order_items.group_by { |i| i.product&.user_id }
      vendor_groups = items_by_vendor.map do |vendor_id, items|
        vs = order.order_vendor_statuses.find { |s| s.vendor_id == vendor_id }
        {
          vendor_id: vendor_id,
          status: vs&.status || order.status,
          items: items.map { |i| item_json(i) }
        }
      end
      base.merge(vendor_groups: vendor_groups)
    end
  end
end
