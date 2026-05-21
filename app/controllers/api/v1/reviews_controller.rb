class Api::V1::ReviewsController < ApplicationController
  before_action :set_product
  before_action :set_review, only: [:destroy]
  skip_before_action :authenticate_user!, only: [:index]

  def index
    reviews = @product.reviews.includes(:user)
    render json: reviews.map { |r| review_json(r) }, status: :ok
  end

  def create
    review = @product.reviews.build(review_params)
    review.user = current_user

    if review.save
      render json: review_json(review), status: :created
    else
      render json: { errors: review.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    if @review.user == current_user
      @review.destroy
      render json: { message: "Reseña eliminada" }, status: :ok
    else
      render json: { error: "No tienes permiso" }, status: :forbidden
    end
  end

  private

  def set_product
    @product = Product.find(params[:product_id])
  end

  def set_review
    @review = @product.reviews.find(params[:id])
  end

  def review_params
    params.require(:review).permit(:rating, :comment)
  end

  def review_json(review)
    {
      id: review.id,
      rating: review.rating,
      comment: review.comment,
      user_email: review.user.email,
      created_at: review.created_at
    }
  end
end