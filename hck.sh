#!/bin/bash

OS_VERSION=$(cat /etc/os-release)
UPTIME=$(uptime -p)
HTTPD_VERSION=$(httpd -v)
HTTPD_STATUS=$(systemctl is-active httpd)

cat <<EOF | sudo tee /var/www/html/health.html
<!DOCTYPE html>
<html>
<head>
    <title>Server Health Check</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; }
        h1 { color: #2c3e50; }
        pre { background: #f4f4f4; padding: 15px; border-radius: 5px; }
        .status { font-weight: bold; color: green; }
        .status.down { color: red; }
    </style>
</head>
<body>
    <h1>Server Health Check</h1>

    <h2>OS Version</h2>
    <pre>$OS_VERSION</pre>

    <h2>OS Uptime</h2>
    <pre>$UPTIME</pre>

    <h2>HTTPD Version</h2>
    <pre>$HTTPD_VERSION</pre>

    <h2>HTTPD Status</h2>
    <pre class="status $( [ "$HTTPD_STATUS" = "active" ] || echo "down" )">
        $HTTPD_STATUS
    </pre>

</body>
</html>
EOF