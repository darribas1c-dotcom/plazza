import client from './client'

export const authApi = {
  login: (email: string, password: string) =>
    client.post('/users/sign_in', { user: { email, password } }),

  register: (email: string, password: string, role: number = 0) =>
    client.post('/users', { user: { email, password, role } }),

  logout: () => client.delete('/users/sign_out'),
}
