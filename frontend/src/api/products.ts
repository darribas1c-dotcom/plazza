import client from './client'

export const productsApi = {
  getAll: (params?: object) => client.get('/api/v1/products', { params }),
  getOne: (id: number) => client.get(`/api/v1/products/${id}`),
  create: (data: object) => client.post('/api/v1/products', data),
  update: (id: number, data: object) => client.patch(`/api/v1/products/${id}`, data),
  getCategories: () => client.get('/api/v1/categories'),
  createCategory: (data: object) => client.post('/api/v1/categories', data),
  delete: (id: number) => client.delete(`/api/v1/products/${id}`),
}
