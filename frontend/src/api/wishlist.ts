import client from './client'

export const wishlistApi = {
  get: () => client.get('/api/v1/wishlist'),
  addItem: (product_id: number) => client.post('/api/v1/wishlist/items', { product_id }),
  removeItem: (item_id: number) => client.delete(`/api/v1/wishlist/items/${item_id}`),
}
