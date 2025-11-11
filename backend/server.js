const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
require('dotenv').config();

const app = express();

// Middleware
app.use(cors());
app.use(express.json());

// MySQL connection
const db = mysql.createConnection({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME
});

// Connect to MySQL
db.connect((err) => {
    if (err) {
        console.error('Database connection failed:', err);
        return;
    }
    console.log('Connected to MySQL database');
});

// ===================== AUTH ROUTES =====================

// Signup route
app.post('/api/signup', async (req, res) => {
    const { username, email, password } = req.body;

    // Validation
    if (!username || !email || !password) {
        return res.status(400).json({ message: 'All fields are required' });
    }

    // Email format validation
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
        return res.status(400).json({ message: 'Invalid email format' });
    }

    try {
        // Check if user already exists
        db.query('SELECT * FROM users WHERE email = ?', [email], async (err, results) => {
            if (err) {
                return res.status(500).json({ message: 'Database error' });
            }

            if (results.length > 0) {
                return res.status(400).json({ message: 'Email already registered' });
            }

            // Hash password
            const hashedPassword = await bcrypt.hash(password, 10);

            // Insert new user
            db.query(
                'INSERT INTO users (username, email, password) VALUES (?, ?, ?)',
                [username, email, hashedPassword],
                (err, result) => {
                    if (err) {
                        return res.status(500).json({ message: 'Error creating account' });
                    }
                    res.status(201).json({ message: 'Account created successfully!' });
                }
            );
        });
    } catch (error) {
        res.status(500).json({ message: 'Server error' });
    }
});

// Login route
app.post('/api/login', (req, res) => {
    const { email, password } = req.body;

    // Validation
    if (!email || !password) {
        return res.status(400).json({ message: 'Email and password are required' });
    }

    // Check user credentials
    db.query('SELECT * FROM users WHERE email = ?', [email], async (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Database error' });
        }

        if (results.length === 0) {
            return res.status(401).json({ message: 'Invalid email or password' });
        }

        const user = results[0];

        // Verify password
        const isPasswordValid = await bcrypt.compare(password, user.password);
        if (!isPasswordValid) {
            return res.status(401).json({ message: 'Invalid email or password' });
        }

        // Generate JWT token
        const token = jwt.sign(
            { id: user.id, email: user.email, username: user.username },
            process.env.JWT_SECRET,
            { expiresIn: '24h' }
        );

        res.json({
            message: 'Login Successful!',
            token,
            user: {
                id: user.id,
                username: user.username,
                email: user.email
            }
        });
    });
});

// ===================== CRUD ROUTES =====================

// Get all data
app.get('/api/data', (req, res) => {
    db.query('SELECT * FROM user_data ORDER BY id DESC', (err, results) => {
        if (err) {
            return res.status(500).json({ message: 'Error fetching data' });
        }
        res.json(results);
    });
});

// Insert data
app.post('/api/data', (req, res) => {
    const { name, email, age } = req.body;

    if (!name || !email || !age) {
        return res.status(400).json({ message: 'All fields are required' });
    }

    db.query(
        'INSERT INTO user_data (name, email, age) VALUES (?, ?, ?)',
        [name, email, age],
        (err, result) => {
            if (err) {
                return res.status(500).json({ message: 'Error inserting data' });
            }
            res.status(201).json({ 
                message: 'Data inserted successfully!',
                id: result.insertId 
            });
        }
    );
});

// Update data
app.put('/api/data/:id', (req, res) => {
    const { id } = req.params;
    const { name, email, age } = req.body;

    if (!name || !email || !age) {
        return res.status(400).json({ message: 'All fields are required' });
    }

    db.query(
        'UPDATE user_data SET name = ?, email = ?, age = ? WHERE id = ?',
        [name, email, age, id],
        (err, result) => {
            if (err) {
                return res.status(500).json({ message: 'Error updating record!' });
            }
            if (result.affectedRows === 0) {
                return res.status(404).json({ message: 'Record not found' });
            }
            res.json({ message: 'Record updated successfully!' });
        }
    );
});

// Delete data
app.delete('/api/data/:id', (req, res) => {
    const { id } = req.params;

    db.query('DELETE FROM user_data WHERE id = ?', [id], (err, result) => {
        if (err) {
            return res.status(500).json({ message: 'Error deleting record' });
        }
        if (result.affectedRows === 0) {
            return res.status(404).json({ message: 'Record not found' });
        }
        res.json({ message: 'Record deleted!' });
    });
});

// Search data
app.get('/api/data/search', (req, res) => {
    const { query } = req.query;

    if (!query) {
        return res.status(400).json({ message: 'Search query is required' });
    }

    db.query(
        'SELECT * FROM user_data WHERE name LIKE ? OR email LIKE ?',
        [`%${query}%`, `%${query}%`],
        (err, results) => {
            if (err) {
                return res.status(500).json({ message: 'Error searching data' });
            }
            res.json(results);
        }
    );
});

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
});
