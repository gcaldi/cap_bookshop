using my.bookshop from '../db/schema';

service CatalogService {
  
  // Exposed entities - full CRUD operations
  entity Books as projection on bookshop.Books;
  entity Authors as projection on bookshop.Authors;
  entity Genres as projection on bookshop.Genres;
  
  // Orders - with composition drill-down
  entity Orders as projection on bookshop.Orders;
  
  // Custom actions
  action submitOrder(book: Books:ID, quantity: Integer) returns Orders;
  
  // Custom functions
  function getBooksInStock() returns array of Books;
  function getTotalValue() returns Decimal(15,2);
}
