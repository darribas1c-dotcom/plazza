import client from './client'

export const returnsApi = {
  getAll: () => client.get('/api/v1/returns'),
  create: (orderId: number, data: { reason: string; description: string }) =>
    client.post(`/api/v1/orders/${orderId}/returns`, { order_return: data }),
}
