#!/bin/bash

/opt/mssql/bin/sqlservr &

echo "Waiting for SQL Server to start..."

# Try connecting every 30s for up to 300s
for i in {1..300};
do
  /opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P "P@ssword" -Q "SELECT 1" > /dev/null 2>&1
  if [ $? -eq 0 ]; then
    echo "SQL Server is up!"
    break
  fi
  echo "SQL Server not ready yet... ($i)"
  sleep 30
done

# Now run your initialization script
echo "Running SQL init script..."
/opt/mssql-tools/bin/sqlcmd -S localhost -U SA -P "P@ssword" -i /usr/config/init-db.sql

# Keep container alive
wait
