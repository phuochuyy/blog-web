-- Grant all privileges to blog user
GRANT ALL PRIVILEGES ON *.* TO 'blog'@'%';
FLUSH PRIVILEGES;

-- Create test database
CREATE DATABASE IF NOT EXISTS blog_test;
GRANT ALL PRIVILEGES ON blog_test.* TO 'blog'@'%';
FLUSH PRIVILEGES;
