import client from './client'

export const ordersApi = {
  getAll: () => client.get('/api/v1/orders'),
  create: (address: string) => client.post('/api/v1/orders', { address }),
  pay: (id: number) => client.post(`/api/v1/orders/${id}/pay`),
  cancel: (id: number) => client.post(`/api/v1/orders/${id}/cancel`),
}
