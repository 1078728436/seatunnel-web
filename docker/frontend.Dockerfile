FROM nginx:stable-alpine
COPY seatunnel-ui/dist/ /usr/share/nginx/html/
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
