import client from './client'

export const adminApi = {
  getUsers: () => client.get('/api/v1/admin/users'),
  deleteUser: (id: number) => client.delete(`/api/v1/admin/users/${id}`),
  getProducts: () => client.get('/api/v1/admin/products'),
  toggleProduct: (id: number, active: boolean) =>
    client.patch(`/api/v1/admin/products/${id}`, { product: { active } }),
}
