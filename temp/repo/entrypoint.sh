#!/bin/bash
set -e

# 确保上传目录存在
mkdir -p /app/uploads
chmod -R 777 /app/uploads

# 启动 MySQL
service mysql start

# 初始化数据库
mysql -u root -e "CREATE DATABASE IF NOT EXISTS yanbian_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -e "CREATE USER IF NOT EXISTS 'yanbian'@'localhost' IDENTIFIED BY 'yanbian123';"
mysql -u root -e "GRANT ALL PRIVILEGES ON yanbian_db.* TO 'yanbian'@'localhost';"
mysql -u root -e "FLUSH PRIVILEGES;"

# 执行 SQL 脚本
if [ -f "/app/backend/src/main/resources/db/01-schema.sql" ]; then
    mysql -u yanbian -pyanbian123 yanbian_db < /app/backend/src/main/resources/db/01-schema.sql
fi
if [ -f "/app/backend/src/main/resources/db/02-data.sql" ]; then
    mysql -u yanbian -pyanbian123 yanbian_db < /app/backend/src/main/resources/db/02-data.sql
fi

# 启动后端 (修改端口并连接到本地 MySQL 33066)
cd /app/backend
java -jar target/*.jar \
    --server.port=38080 \
    --spring.datasource.url="jdbc:mysql://localhost:33066/yanbian_db?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true" \
    --spring.datasource.username=yanbian \
    --spring.datasource.password=yanbian123 \
    &

# 启动 Nginx
service nginx start

# 保持容器运行
tail -f /var/log/nginx/access.log
