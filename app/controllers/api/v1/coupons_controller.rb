class Api::V1::CouponsController < ApplicationController
  before_action :authenticate_user!

  def validate
    coupon = Coupon.find_by(code: params[:code])

    if coupon.nil?
      return render json: { error: "Cupón no encontrado" }, status: :not_found
    end

    unless coupon.active?
      return render json: { error: "Cupón inválido o expirado" }, status: :unprocessable_entity
    end

    render json: {
      code: coupon.code,
      discount_type: coupon.discount_type,
      discount_value: coupon.discount_value
    }, status: :ok
  end
end