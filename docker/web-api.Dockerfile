FROM eclipse-temurin:8-jre-alpine

ARG SEATUNNEL_VERSION=2.3.11
ARG MYSQL_DRIVER_VERSION=8.0.33

RUN apk add --no-cache bash curl wget netcat-openbsd mariadb-client

RUN wget -nv -t 3 -T 60 "https://dlcdn.apache.org/seatunnel/${SEATUNNEL_VERSION}/apache-seatunnel-${SEATUNNEL_VERSION}-bin.tar.gz" -O /tmp/engine.tar.gz && \
    tar -xzf /tmp/engine.tar.gz -C /opt/ && \
    mv /opt/apache-seatunnel-${SEATUNNEL_VERSION} /opt/seatunnel && \
    rm /tmp/engine.tar.gz
ENV SEATUNNEL_HOME=/opt/seatunnel

RUN cd /opt/seatunnel && \
    chmod +x bin/*.sh && \
    sh bin/install-plugin.sh ${SEATUNNEL_VERSION} || true && \
    wget -nv -t 3 -T 60 "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/${MYSQL_DRIVER_VERSION}/mysql-connector-j-${MYSQL_DRIVER_VERSION}.jar" -O "lib/mysql-connector-j-${MYSQL_DRIVER_VERSION}.jar" || true

COPY ./app.jar /app/app.jar
COPY ./lib /app/lib
COPY ./plugins /app/plugins
COPY ./web /app/web
COPY ./init.sql /app/init.sql
COPY ./docker/entrypoint.sh /app/entrypoint.sh

RUN chmod +x /app/entrypoint.sh

WORKDIR /app
EXPOSE 9527
ENTRYPOINT ["/app/entrypoint.sh"]
