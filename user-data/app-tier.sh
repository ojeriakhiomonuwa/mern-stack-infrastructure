#!/bin/bash

# Update system packages
yum update -y

# Install Node.js 18.x
curl -sL https://rpm.nodesource.com/setup_18.x | sudo bash -
yum install -y nodejs git

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install
rm -rf aws awscliv2.zip

# Create application directory
mkdir -p /opt/todo-app
cd /opt/todo-app

# Create a basic Node.js/Express API
cat > package.json << 'EOF'
{
  "name": "mern-todo-api",
  "version": "1.0.0",
  "description": "MERN Todo App API",
  "main": "server.js",
  "scripts": {
    "start": "node server.js",
    "dev": "nodemon server.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "cors": "^2.8.5",
    "mysql2": "^3.6.0",
    "dotenv": "^16.3.1"
  },
  "devDependencies": {
    "nodemon": "^3.0.1"
  }
}
EOF

# Install dependencies
npm install

# Create the Express server
cat > server.js << 'EOF'
const express = require('express');
const cors = require('cors');
const mysql = require('mysql2');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json());

// Database connection configuration
const dbConfig = {
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
};

// Create database connection pool
const pool = mysql.createPool(dbConfig);

// Health check endpoint
app.get('/api/health', (req, res) => {
  pool.getConnection((err, connection) => {
    if (err) {
      console.error('Database connection failed:', err);
      return res.status(500).json({
        status: 'unhealthy',
        message: 'Database connection failed',
        timestamp: new Date().toISOString()
      });
    }

    connection.release();
    res.json({
      status: 'healthy',
      message: 'API server is running and database is connected',
      timestamp: new Date().toISOString(),
      version: '1.0.0'
    });
  });
});

// Get all todos
app.get('/api/todos', (req, res) => {
  const query = 'SELECT * FROM todos ORDER BY created_at DESC';

  pool.query(query, (err, results) => {
    if (err) {
      console.error('Error fetching todos:', err);
      return res.status(500).json({ error: 'Failed to fetch todos' });
    }
    res.json(results);
  });
});

// Create a new todo
app.post('/api/todos', (req, res) => {
  const { title, description } = req.body;

  if (!title) {
    return res.status(400).json({ error: 'Title is required' });
  }

  const query = 'INSERT INTO todos (title, description, completed) VALUES (?, ?, false)';

  pool.query(query, [title, description || ''], (err, results) => {
    if (err) {
      console.error('Error creating todo:', err);
      return res.status(500).json({ error: 'Failed to create todo' });
    }

    res.status(201).json({
      id: results.insertId,
      title,
      description: description || '',
      completed: false,
      created_at: new Date()
    });
  });
});

// Update a todo
app.put('/api/todos/:id', (req, res) => {
  const { id } = req.params;
  const { title, description, completed } = req.body;

  const query = 'UPDATE todos SET title = ?, description = ?, completed = ? WHERE id = ?';

  pool.query(query, [title, description, completed, id], (err, results) => {
    if (err) {
      console.error('Error updating todo:', err);
      return res.status(500).json({ error: 'Failed to update todo' });
    }

    if (results.affectedRows === 0) {
      return res.status(404).json({ error: 'Todo not found' });
    }

    res.json({ message: 'Todo updated successfully' });
  });
});

// Delete a todo
app.delete('/api/todos/:id', (req, res) => {
  const { id } = req.params;

  const query = 'DELETE FROM todos WHERE id = ?';

  pool.query(query, [id], (err, results) => {
    if (err) {
      console.error('Error deleting todo:', err);
      return res.status(500).json({ error: 'Failed to delete todo' });
    }

    if (results.affectedRows === 0) {
      return res.status(404).json({ error: 'Todo not found' });
    }

    res.json({ message: 'Todo deleted successfully' });
  });
});

// Initialize database tables
const initDatabase = () => {
  const createTableQuery = `
    CREATE TABLE IF NOT EXISTS todos (
      id INT AUTO_INCREMENT PRIMARY KEY,
      title VARCHAR(255) NOT NULL,
      description TEXT,
      completed BOOLEAN DEFAULT false,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    )
  `;

  pool.query(createTableQuery, (err) => {
    if (err) {
      console.error('Error creating todos table:', err);
    } else {
      console.log('Database initialized successfully');
    }
  });
};

// Start server
app.listen(PORT, () => {
  console.log(`Server running on port $${PORT}`);
  console.log(`Environment: $${process.env.NODE_ENV || 'development'}`);

  // Initialize database after a short delay to ensure connection is ready
  setTimeout(initDatabase, 2000);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received, shutting down gracefully');
  pool.end(() => {
    process.exit(0);
  });
});
EOF

# Get database credentials from AWS Secrets Manager
DB_SECRET=$(aws secretsmanager get-secret-value --secret-id ${secret_arn} --region ${aws_region} --query SecretString --output text)
DB_PASSWORD=$(echo $DB_SECRET | node -pe "JSON.parse(require('fs').readFileSync('/dev/stdin', 'utf8')).password")

# Create environment file
cat > .env << EOF
NODE_ENV=production
PORT=5000
DB_HOST=${db_endpoint}
DB_USER=admin
DB_PASSWORD=$DB_PASSWORD
DB_NAME=${db_name}
EOF

# Create systemd service
cat > /etc/systemd/system/todo-app.service << 'EOF'
[Unit]
Description=MERN Todo App API
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/opt/todo-app
Environment=NODE_ENV=production
ExecStart=/usr/bin/node server.js
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Change ownership
chown -R ec2-user:ec2-user /opt/todo-app

# Enable and start the service
systemctl daemon-reload
systemctl enable todo-app
systemctl start todo-app

# Install CloudWatch agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Log installation completion
echo "App tier setup completed at $(date)" >> /var/log/app-tier-setup.log
echo "Service status: $(systemctl is-active todo-app)" >> /var/log/app-tier-setup.log