import client from './client'

export const cartApi = {
  get: () => client.get('/api/v1/cart'),
  addItem: (product_id: number, quantity: number) =>
    client.post('/api/v1/cart/items', { product_id, quantity }),
  removeItem: (item_id: number) => client.delete(`/api/v1/cart/items/${item_id}`),
  clear: () => client.delete('/api/v1/cart'),
}
