class Api::V1::ReturnsController < ApplicationController
  def index
    returns = current_user.orders
      .includes(order_return: {})
      .map(&:order_return)
      .compact
    render json: returns.map { |r| return_json(r) }
  end

  def create
    order = current_user.orders.find(params[:order_id])

    if order.order_return.present?
      return render json: { error: "Ya existe una solicitud de devolución para este pedido" }, status: :unprocessable_entity
    end

    unless order.paid? || order.delivered?
      return render json: { error: "Solo se pueden devolver pedidos pagados o entregados" }, status: :unprocessable_entity
    end

    order_return = order.build_order_return(
      user: current_user,
      reason: return_params[:reason],
      description: return_params[:description]
    )

    if order_return.save
      render json: return_json(order_return), status: :created
    else
      render json: { errors: order_return.errors.full_messages }, status: :unprocessable_entity
    end
  end

  private

  def return_params
    params.require(:order_return).permit(:reason, :description)
  end

  def return_json(r)
    {
      id: r.id,
      order_id: r.order_id,
      reason: r.reason,
      description: r.description,
      status: r.status,
      created_at: r.created_at
    }
  end
end
