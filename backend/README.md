# Backend Server Setup Guide

## Quick Start

1. **Install Node.js** (if not already installed)
   - Download: https://nodejs.org/
   - Verify: `node --version`

2. **Setup MySQL Database**
   - Start MySQL service
   - Import `database.sql` (see options below)

3. **Configure Environment**
   - Edit `.env` file with your MySQL credentials

4. **Install Dependencies**
   ```bash
   npm install
   ```

5. **Start Server**
   ```bash
   npm start
   ```
   OR double-click `START_BACKEND.bat` (Windows)

## Detailed Setup

### MySQL Setup Options

#### Option 1: Using XAMPP (Easiest for Windows)
1. Download and install XAMPP
2. Start Apache and MySQL from XAMPP Control Panel
3. Open phpMyAdmin: http://localhost/phpmyadmin
4. Click "SQL" tab
5. Copy contents of `database.sql` and click "Go"

#### Option 2: MySQL Workbench
1. Open MySQL Workbench
2. Connect to your local MySQL server
3. Go to File → Run SQL Script
4. Select `database.sql`
5. Execute

#### Option 3: Command Line
```bash
mysql -u root -p < database.sql
```

### Environment Configuration

Edit `.env` file:

```env
# For XAMPP users
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=
DB_NAME=flutter_app

# For standalone MySQL (update password)
# DB_PASSWORD=your_mysql_password

JWT_SECRET=change_this_to_random_string_12345
PORT=3000
```

## Testing the Backend

### Test 1: Check if server is running
Open browser: `http://localhost:3000/api/data`

Expected: JSON array (empty or with sample data)

### Test 2: Test signup endpoint
Use Postman or similar tool:
```
POST http://localhost:3000/api/signup
Content-Type: application/json

{
  "username": "testuser",
  "email": "test@example.com",
  "password": "password123"
}
```

Expected Response:
```json
{
  "message": "Account created successfully!"
}
```

### Test 3: Test login endpoint
```
POST http://localhost:3000/api/login
Content-Type: application/json

{
  "email": "test@example.com",
  "password": "password123"
}
```

Expected Response:
```json
{
  "message": "Login Successful!",
  "token": "jwt_token_here",
  "user": {
    "id": 1,
    "username": "testuser",
    "email": "test@example.com"
  }
}
```

## API Endpoints

### Authentication
- `POST /api/signup` - Register new user
- `POST /api/login` - User login

### CRUD Operations
- `GET /api/data` - Get all records
- `POST /api/data` - Insert new record
- `PUT /api/data/:id` - Update record by ID
- `DELETE /api/data/:id` - Delete record by ID
- `GET /api/data/search?query=searchterm` - Search records

## Troubleshooting

### Error: "Cannot find module 'express'"
**Solution:** Run `npm install`

### Error: "Access denied for user 'root'@'localhost'"
**Solution:** Check DB_PASSWORD in `.env` file

### Error: "connect ECONNREFUSED"
**Solution:** 
- Make sure MySQL is running
- Check DB_HOST and PORT in `.env`

### Error: "ER_BAD_DB_ERROR: Unknown database"
**Solution:** 
- Run the `database.sql` script
- Or manually create database: `CREATE DATABASE flutter_app;`

### Error: "Port 3000 already in use"
**Solution:** 
- Change PORT in `.env` to 3001
- Update Flutter app's `api_service.dart` accordingly

## Development Mode

For auto-restart on file changes:

```bash
npm install -g nodemon
npm run dev
```

## Production Deployment

For production, consider:
1. Use environment variables for sensitive data
2. Enable HTTPS
3. Use a process manager (PM2)
4. Set up proper error logging
5. Use connection pooling for database

## Support

If you encounter issues:
1. Check MySQL is running
2. Verify credentials in `.env`
3. Check terminal for error messages
4. Ensure port 3000 is not blocked by firewall
