module.exports = function() {
  
  // Before READ - Add custom logic before reading data
  this.before('READ', 'Books', async (req) => {
    console.log('>> Reading books...');
    // You can modify the query here
    // req.query.where({ stock: { '>': 0 } });
  });

  // After READ - Transform or enrich data after reading
  this.after('READ', 'Books', (books) => {
    // Ensure books is an array
    const bookArray = Array.isArray(books) ? books : [books];
    
    // Add a virtual field to each book
    bookArray.forEach(book => {
      if (book) {
        book.availability = book.stock > 0 ? 'In Stock' : 'Out of Stock';
      }
    });
    
    return books;
  });

  // Before CREATE - Validation
  this.before('CREATE', 'Books', async (req) => {
    const { stock, price } = req.data;
    
    if (stock < 0) {
      req.error(400, 'Stock cannot be negative');
    }
    
    if (price <= 0) {
      req.error(400, 'Price must be greater than zero');
    }
  });

  // Before UPDATE - Track changes
  this.before('UPDATE', 'Books', async (req) => {
    console.log('>> Updating book with data:', req.data);
  });

  // Custom action - Submit an order
  this.on('submitOrder', async (req) => {
    const { book, quantity } = req.data;
    const { Orders, Books } = this.entities;
    
    // Get the book
    const bookData = await SELECT.one.from(Books).where({ ID: book });
    
    if (!bookData) {
      return req.error(404, `Book with ID ${book} not found`);
    }
    
    if (bookData.stock < quantity) {
      return req.error(400, `Not enough stock. Available: ${bookData.stock}`);
    }
    
    // Calculate total
    const netAmount = bookData.price * quantity;
    
    // Create order
    const order = await INSERT.into(Orders).entries({
      OrderNo: `ORD-${Date.now()}`,
      total: netAmount,
      currency_code: bookData.currency_code,
      Items: [{
        book_ID: book,
        amount: quantity,
        netAmount: netAmount
      }]
    });
    
    // Update stock
    await UPDATE(Books)
      .set({ stock: bookData.stock - quantity })
      .where({ ID: book });
    
    return order;
  });

  // Custom function - Get books in stock
  this.on('getBooksInStock', async (req) => {
    const { Books } = this.entities;
    return await SELECT.from(Books).where({ stock: { '>': 0 } });
  });

  // Custom function - Get total inventory value
  this.on('getTotalValue', async (req) => {
    const { Books } = this.entities;
    const books = await SELECT.from(Books);
    
    const total = books.reduce((sum, book) => {
      return sum + (book.price * book.stock);
    }, 0);
    
    return total;
  });

};
