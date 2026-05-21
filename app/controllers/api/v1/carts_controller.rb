class Api::V1::CartsController < ApplicationController
  before_action :set_cart

  def show
    render json: cart_json(@cart), status: :ok
  end

  def add_item
    product = Product.find(params[:product_id])

    if product.stock < params[:quantity].to_i
      return render json: { error: "Stock insuficiente" }, status: :unprocessable_entity
    end

    item = @cart.cart_items.find_or_initialize_by(product: product)
    item.quantity = (item.quantity || 0) + params[:quantity].to_i

    if item.save
      render json: cart_json(@cart), status: :ok
    else
      render json: { errors: item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def remove_item
    item = @cart.cart_items.find(params[:item_id])
    item.destroy
    render json: cart_json(@cart), status: :ok
  end

  def clear
    @cart.cart_items.destroy_all
    render json: { message: "Carrito vaciado" }, status: :ok
  end

  private

  def set_cart
    @cart = current_user.cart || current_user.create_cart
  end

  def cart_json(cart)
    {
      id: cart.id,
      total: cart.total,
      items: cart.cart_items.includes(:product).map do |item|
        {
          id: item.id,
          quantity: item.quantity,
          product: {
            id: item.product.id,
            name: item.product.name,
            price: item.product.price
          }
        }
      end
    }
  end
end