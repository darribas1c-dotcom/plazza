class Api::V1::OrdersController < ApplicationController
  before_action :set_order, only: [:show, :cancel]

  def index
    @orders = current_user.orders.includes(:order_items)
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
    order = current_user.orders.find(params[:id])

    if order.pending?
      order.update(status: :paid)
      render json: { message: "Pago realizado correctamente", order: order_json(order) }, status: :ok
    else
      render json: { error: "Este pedido no se puede pagar" }, status: :unprocessable_entity
    end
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
    @order = current_user.orders.find(params[:id])
  end

  def order_json(order)
    {
      id: order.id,
      status: order.status,
      total_price: order.total_price,
      address: order.address,
      created_at: order.created_at,
      items: order.order_items.map do |item|
        {
          id: item.id,
          quantity: item.quantity,
          unit_price: item.unit_price,
          product_id: item.product_id
        }
      end
    }
  end
end