class Api::V1::WishlistsController < ApplicationController
  before_action :set_wishlist

  def show
    render json: wishlist_json(@wishlist), status: :ok
  end

  def add_item
    product = Product.find(params[:product_id])
    item = @wishlist.wishlist_items.build(product: product)

    if item.save
      render json: wishlist_json(@wishlist), status: :ok
    else
      render json: { errors: item.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def remove_item
    item = @wishlist.wishlist_items.find(params[:item_id])
    item.destroy
    render json: wishlist_json(@wishlist), status: :ok
  end

  private

  def set_wishlist
    @wishlist = current_user.wishlist || current_user.create_wishlist
  end

  def wishlist_json(wishlist)
    {
      id: wishlist.id,
      items: wishlist.wishlist_items.includes(:product).map do |item|
        {
          id: item.id,
          product: {
            id: item.product.id,
            name: item.product.name,
            price: item.product.price,
            slug: item.product.slug
          }
        }
      end
    }
  end
end