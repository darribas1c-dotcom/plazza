puts "Limpiando base de datos..."
OrderItem.destroy_all
Order.destroy_all
CartItem.destroy_all
Cart.destroy_all
Product.destroy_all
Category.destroy_all
User.destroy_all

puts "Creando usuarios..."

admin = User.create!(
  email: "admin@plazza.com",
  password: "password123",
  role: :admin
)

seller = User.create!(
  email: "vendedor@plazza.com",
  password: "password123",
  role: :seller
)

buyer = User.create!(
  email: "comprador@plazza.com",
  password: "password123",
  role: :buyer
)

puts "Creando categorías..."

electronica = Category.create!(name: "Electrónica")
ropa = Category.create!(name: "Ropa")
hogar = Category.create!(name: "Hogar")

puts "Creando productos..."

Product.create!(name: "iPhone 15", price: 999.99, stock: 20, category: electronica, user: seller, active: true)
Product.create!(name: "Samsung Galaxy S24", price: 849.99, stock: 15, category: electronica, user: seller, active: true)
Product.create!(name: "MacBook Pro", price: 1999.99, stock: 10, category: electronica, user: seller, active: true)
Product.create!(name: "Camiseta Básica", price: 19.99, stock: 50, category: ropa, user: seller, active: true)
Product.create!(name: "Vaqueros Slim", price: 49.99, stock: 30, category: ropa, user: seller, active: true)
Product.create!(name: "Sofá 3 plazas", price: 599.99, stock: 5, category: hogar, user: seller, active: true)
Product.create!(name: "Lámpara de escritorio", price: 34.99, stock: 25, category: hogar, user: seller, active: true)

puts "¡Seeds completados!"
puts "Admin: admin@plazza.com / password123"
puts "Vendedor: vendedor@plazza.com / password123"
puts "Comprador: comprador@plazza.com / password123"