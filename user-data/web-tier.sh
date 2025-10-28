#!/bin/bash

# Update system packages
yum update -y

# Install Node.js 18.x
curl -sL https://rpm.nodesource.com/setup_18.x | sudo bash -
yum install -y nodejs git

# Install nginx
yum install -y nginx

# Start and enable nginx
systemctl start nginx
systemctl enable nginx

# Create application directory
mkdir -p /var/www/html
cd /var/www/html

# Clone your MERN todo app repository (replace with your actual repo)
# git clone https://github.com/yourusername/mern-todo-app.git
# cd mern-todo-app

# For now, create a simple React placeholder
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MERN Todo App</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .container {
            background-color: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        h1 {
            color: #333;
            text-align: center;
        }
        .status {
            background-color: #e8f5e8;
            border: 1px solid #4CAF50;
            padding: 15px;
            border-radius: 5px;
            margin-top: 20px;
        }
        .api-endpoint {
            background-color: #f0f8ff;
            border: 1px solid #007acc;
            padding: 10px;
            border-radius: 5px;
            margin: 10px 0;
            font-family: monospace;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 MERN Todo App - Web Tier</h1>
        <div class="status">
            <h3>✅ Web Tier Status: Running</h3>
            <p><strong>Instance Type:</strong> Frontend Server</p>
            <p><strong>Technology:</strong> React.js (placeholder)</p>
            <p><strong>Load Balancer:</strong> Connected to External ALB</p>
        </div>

        <h3>API Connection</h3>
        <div class="api-endpoint">
            <strong>Internal API Endpoint:</strong> http://${internal_alb_dns}
        </div>

        <h3>Next Steps</h3>
        <ul>
            <li>Deploy your React application code</li>
            <li>Configure API endpoints to connect to the app tier</li>
            <li>Set up proper routing and state management</li>
        </ul>

        <div class="status" style="background-color: #fff3cd; border-color: #ffc107;">
            <strong>Note:</strong> This is a placeholder page. Replace with your actual React application.
        </div>
    </div>

    <script>
        // Test API connectivity
        const apiEndpoint = 'http://${internal_alb_dns}/api/health';
        console.log('API Endpoint:', apiEndpoint);

        // Add your React app initialization here
    </script>
</body>
</html>
EOF

# Configure nginx to serve the React app
cat > /etc/nginx/conf.d/default.conf << 'EOF'
server {
    listen 80;
    server_name _;

    location / {
        root /var/www/html;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    # Proxy API requests to internal ALB
    location /api/ {
        proxy_pass http://${internal_alb_dns}/;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # Health check endpoint
    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }
}
EOF

# Remove default nginx config
rm -f /etc/nginx/nginx.conf.default

# Restart nginx
systemctl restart nginx

# Install CloudWatch agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Log installation completion
echo "Web tier setup completed at $(date)" >> /var/log/web-tier-setup.log