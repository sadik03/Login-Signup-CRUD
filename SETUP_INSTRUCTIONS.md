# Login/Signup App with CRUD Operations

## Features Implemented

### 1. **Signup Screen**
- Username, Email, and Password input fields
- Validation for empty fields
- Email format validation (user@gmail.com)
- Password hashing for security
- Stores user details in MySQL database
- Shows "Account created successfully!" message
- Redirects to Login Screen after successful signup

### 2. **Login Screen**
- Email and Password input fields
- Authentication against MySQL database
- Shows "Login Successful!" for valid credentials
- Shows "Invalid email or password" for invalid credentials
- Navigates to Home Screen on successful login
- Session management with JWT tokens

### 3. **Home Screen**
- Displays "Welcome, <Username>"
- Logout button that clears session
- Full CRUD functionality for data management
- Search functionality by name or email

### 4. **CRUD Module**
- **Insert Data**: Add new records with Name, Email, and Age
- **View Data**: Display all records in a scrollable list
- **Update Data**: Edit existing records
- **Delete Data**: Remove records with confirmation
- **Search**: Filter records by name or email
- Toast messages for all operations

## Setup Instructions

### Prerequisites
1. Flutter SDK installed (version 3.9.2 or higher)
2. Node.js installed (version 14 or higher)
3. MySQL Server installed and running
4. Android Studio or VS Code with Flutter extensions

### Backend Setup

1. **Navigate to backend folder:**
   ```bash
   cd backend
   ```

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Setup MySQL Database:**
   - Open MySQL command line or MySQL Workbench
   - Run the SQL script in `backend/database.sql`
   - This will create the database, tables, and sample data

4. **Configure Database Connection:**
   - Edit `backend/.env` file
   - Update the following values with your MySQL credentials:
     ```
     DB_HOST=localhost
     DB_USER=root
     DB_PASSWORD=your_mysql_password
     DB_NAME=flutter_app
     ```

5. **Start the backend server:**
   ```bash
   npm start
   ```
   The server will run on `http://localhost:3000`

### Flutter App Setup

1. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

2. **Configure API URL:**
   - If using Android Emulator: No changes needed (uses 10.0.2.2:3000)
   - If using iOS Simulator: Edit `lib/services/api_service.dart` and change baseUrl to `http://localhost:3000/api`
   - If using physical device: Edit `lib/services/api_service.dart` and change baseUrl to `http://YOUR_COMPUTER_IP:3000/api`

3. **Run the Flutter app:**
   ```bash
   flutter run
   ```

## Testing the Application

### Test Signup:
1. Launch the app
2. Click "Sign Up" on the login screen
3. Enter:
   - Username: testuser
   - Email: test@gmail.com
   - Password: password123
4. Click "Sign Up" button
5. You should see "Account created successfully!" and be redirected to login

### Test Login:
1. Enter the email and password you just created
2. Click "Login"
3. You should see "Login Successful!" and be taken to the Home Screen

### Test CRUD Operations:
1. **Add Data**: Click the floating "Add Data" button
   - Enter Name, Email, and Age
   - Click "Insert"
   
2. **View Data**: All records are displayed in the list

3. **Edit Data**: Click the edit icon on any record
   - Modify the fields
   - Click "Update"

4. **Delete Data**: Click the delete icon on any record
   - Confirm deletion

5. **Search**: Use the search bar at the top
   - Type a name or email to filter results

### Test Logout:
1. Click the logout icon in the app bar
2. You'll be returned to the login screen
3. Session is cleared

## API Endpoints

### Authentication
- `POST /api/signup` - Register new user
- `POST /api/login` - User login

### CRUD Operations
- `GET /api/data` - Get all records
- `POST /api/data` - Insert new record
- `PUT /api/data/:id` - Update record
- `DELETE /api/data/:id` - Delete record
- `GET /api/data/search?query=` - Search records

## Troubleshooting

### Common Issues:

1. **Connection Error:**
   - Ensure backend server is running
   - Check API URL configuration in `api_service.dart`
   - Verify MySQL is running

2. **Database Error:**
   - Check MySQL credentials in `.env`
   - Ensure database and tables are created
   - Verify MySQL service is running

3. **Flutter Build Issues:**
   - Run `flutter clean`
   - Run `flutter pub get`
   - Restart IDE

## Security Notes

- Passwords are hashed using bcrypt before storage
- JWT tokens are used for session management
- API endpoints should use HTTPS in production
- Update JWT_SECRET in production environment

## Additional Features

- Pull-to-refresh on data list
- Form validation with proper error messages
- Loading indicators for async operations
- Responsive UI design
- Session persistence across app restarts
