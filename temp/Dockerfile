# 使用 Ubuntu 22.04 作为基础镜像
FROM ubuntu:22.04

# 设置环境变量，避免交互式安装
ENV DEBIAN_FRONTEND=noninteractive

# 更新并安装必要的依赖
RUN apt-get update && apt-get install -y \
    software-properties-common \
    openjdk-17-jdk \
    nginx \
    maven \
    wget \
    curl \
    gnupg \
    lsb-release \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 安装 Node.js 20 (在添加 MySQL 仓库之前)
RUN mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/* \
    && node --version \
    && npm --version

# 添加 MySQL 官方仓库并安装 MySQL
RUN wget https://dev.mysql.com/get/mysql-apt-config_0.8.29-1_all.deb \
    && echo "mysql-apt-config mysql-apt-config/select-server select mysql-8.0" | debconf-set-selections \
    && DEBIAN_FRONTEND=noninteractive dpkg -i mysql-apt-config_0.8.29-1_all.deb || true \
    && rm -f /etc/apt/sources.list.d/mysql.list || true \
    && apt-get update \
    && apt-get install -y mysql-server || apt-get install -y --allow-unauthenticated mysql-server \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f mysql-apt-config_0.8.29-1_all.deb

# 设置工作目录
WORKDIR /app

# 复制项目文件
COPY repo /app

# 配置 MySQL：修改端口为 33066
RUN sed -i 's/^#*\s*port\s*=.*/port = 33066/' /etc/mysql/mysql.conf.d/mysqld.cnf \
    && grep -E "^port\s*=" /etc/mysql/mysql.conf.d/mysqld.cnf || echo "port = 33066" >> /etc/mysql/mysql.conf.d/mysqld.cnf

# 构建后端
RUN cd backend && mvn clean package -DskipTests

# 构建前端
RUN cd frontend && npm config set registry https://registry.npmmirror.com && npm install && npm run build

# 配置 Nginx
COPY repo/nginx.conf /etc/nginx/sites-available/default

# 复制并设置启动脚本
COPY repo/entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

# 暴露端口
EXPOSE 30606 38080 33066

# 启动容器
ENTRYPOINT ["/app/entrypoint.sh"]
