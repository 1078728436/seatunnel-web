#!/bin/sh
DB_HOST=${SEATUNNEL_WEB_DATABASE_HOST:-mysql}
DB_PORT=${SEATUNNEL_WEB_DATABASE_PORT:-3306}
DB_USER=${SPRING_DATASOURCE_USERNAME:-root}
DB_PASS=${SPRING_DATASOURCE_PASSWORD:-root}

export MYSQL_PWD=$DB_PASS

echo "⏳ 等待元数据库 ($DB_HOST:$DB_PORT) 就绪..."
until nc -z "$DB_HOST" "$DB_PORT"; do sleep 2; done

echo "🔧 检查数据库表结构..."
# 检查 user 表是否已存在，存在则跳过初始化，防止重启清空数据
TABLE_EXISTS=$(mariadb -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'seatunnel' AND table_name = 'user';" 2>/dev/null || echo "0")

if [ "$TABLE_EXISTS" = "0" ] || [ -z "$TABLE_EXISTS" ]; then
  echo "🚀 检测到空库，执行官方 SQL 初始化..."
  mariadb -h"$DB_HOST" -P"$DB_PORT" -u"$DB_USER" < /app/init.sql || echo "⚠️ 建表警告：可能部分表已存在"
else
  echo "✅ 数据库表已存在，跳过初始化操作，保护现有数据。"
fi

echo "🔥 启动 Zeta 引擎..."
/opt/seatunnel/bin/seatunnel-cluster.sh -d

echo "🚀 启动 Web 应用..."
cd /app
export JWT_SECRET_KEY=${JWT_SECRET_KEY:-"a3f5c8d2e1b4098765432109abcdef12"}
exec java -Xms512m -Xmx1024m -Djwt.secretKey=$JWT_SECRET_KEY -cp "app.jar:lib/*:plugins/*:." org.apache.seatunnel.app.SeatunnelApplication
