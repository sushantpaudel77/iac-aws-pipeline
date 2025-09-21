resource "aws_instance" "web" {
  count                       = length(var.ec2_names)
  ami                         = data.aws_ami.amazon-2.id
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  vpc_security_group_ids      = [var.sg_id]
  subnet_id                   = var.subnets[count.index]
  availability_zone           = data.aws_availability_zones.available.names[count.index]
  user_data                   = <<EOF
    #!/bin/bash
    sudo yum update -y
    sudo yum install -y httpd git

    # Get instance metadata
    export META_INST_ID=`curl -s http://169.254.169.254/latest/meta-data/instance-id`
    export META_INST_TYPE=`curl -s http://169.254.169.254/latest/meta-data/instance-type`
    export META_INST_AZ=`curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone`

    # Create the HTML file
    cd /var/www/html
    cat > index.html << 'HTML'
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Amazon EC2 Instance Status</title>
        <style>
            @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');
            
            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }
            
            body {
                font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                min-height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                padding: 20px;
            }
            
            .container {
                background: rgba(255, 255, 255, 0.95);
                backdrop-filter: blur(10px);
                border-radius: 20px;
                padding: 40px;
                box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
                border: 1px solid rgba(255, 255, 255, 0.2);
                max-width: 500px;
                width: 100%;
                text-align: center;
                animation: slideUp 0.6s ease-out;
            }
            
            @keyframes slideUp {
                from {
                    opacity: 0;
                    transform: translateY(30px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }
            
            .status-badge {
                display: inline-flex;
                align-items: center;
                gap: 8px;
                background: linear-gradient(135deg, #00b894, #00cec9);
                color: white;
                padding: 8px 16px;
                border-radius: 25px;
                font-size: 14px;
                font-weight: 500;
                margin-bottom: 24px;
                box-shadow: 0 4px 12px rgba(0, 184, 148, 0.3);
            }
            
            .status-dot {
                width: 8px;
                height: 8px;
                background: white;
                border-radius: 50%;
                animation: pulse 2s infinite;
            }
            
            @keyframes pulse {
                0% { opacity: 1; }
                50% { opacity: 0.5; }
                100% { opacity: 1; }
            }
            
            h1 {
                color: #2d3436;
                font-size: 28px;
                font-weight: 700;
                margin-bottom: 32px;
                line-height: 1.2;
            }
            
            .info-grid {
                display: grid;
                gap: 20px;
                margin-bottom: 32px;
            }
            
            .info-card {
                background: #f8f9fa;
                border-radius: 12px;
                padding: 20px;
                border-left: 4px solid #6c5ce7;
                transition: all 0.3s ease;
            }
            
            .info-card:hover {
                transform: translateY(-2px);
                box-shadow: 0 8px 20px rgba(108, 92, 231, 0.1);
            }
            
            .info-label {
                color: #636e72;
                font-size: 14px;
                font-weight: 500;
                margin-bottom: 8px;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }
            
            .info-value {
                color: #2d3436;
                font-size: 18px;
                font-weight: 600;
                font-family: 'Monaco', 'Menlo', monospace;
                background: white;
                padding: 8px 12px;
                border-radius: 6px;
                word-break: break-all;
            }
            
            .footer {
                color: #636e72;
                font-size: 12px;
                margin-top: 24px;
                padding-top: 20px;
                border-top: 1px solid #e9ecef;
            }
            
            .aws-logo {
                font-weight: 700;
                color: #ff9500;
            }
            
            @media (max-width: 480px) {
                .container {
                    padding: 30px 20px;
                }
                
                h1 {
                    font-size: 24px;
                }
                
                .info-value {
                    font-size: 16px;
                }
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="status-badge">
                <div class="status-dot"></div>
                Instance Running
            </div>
            
            <h1>EC2 Instance Dashboard</h1>
            
            <div class="info-grid">
                <div class="info-card">
                    <div class="info-label">Instance ID</div>
                    <div class="info-value">INSTANCE_ID_PLACEHOLDER</div>
                </div>
                
                <div class="info-card">
                    <div class="info-label">Instance Type</div>
                    <div class="info-value">INSTANCE_TYPE_PLACEHOLDER</div>
                </div>
                
                <div class="info-card">
                    <div class="info-label">Availability Zone</div>
                    <div class="info-value">AVAILABILITY_ZONE_PLACEHOLDER</div>
                </div>
            </div>
            
            <div class="footer">
                Powered by <span class="aws-logo">AWS</span> EC2 • Instance deployed successfully
            </div>
        </div>
    </body>
    </html>
    HTML

    # Replace placeholders with actual values
    sed -i "s/INSTANCE_ID_PLACEHOLDER/$META_INST_ID/g" index.html
    sed -i "s/INSTANCE_TYPE_PLACEHOLDER/$META_INST_TYPE/g" index.html
    sed -i "s/AVAILABILITY_ZONE_PLACEHOLDER/$META_INST_AZ/g" index.html

    # Start and enable Apache
    sudo systemctl start httpd
    sudo systemctl enable httpd

    # Set proper permissions
    sudo chown -R apache:apache /var/www/html
    sudo chmod -R 755 /var/www/html
EOF
  tags = {
    Name = var.ec2_names[count.index]
  }
}
