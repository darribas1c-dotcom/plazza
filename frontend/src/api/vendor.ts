import client from './client'

export const vendorApi = {
  getOrders: () => client.get('/api/v1/vendor/orders'),
  updateOrderStatus: (id: number, status: 'shipped' | 'delivered') =>
    client.patch(`/api/v1/vendor/orders/${id}`, { status }),
  getReturns: () => client.get('/api/v1/vendor/returns'),
  updateReturn: (id: number, status: 'approved' | 'rejected') =>
    client.patch(`/api/v1/vendor/returns/${id}`, { status }),
}
