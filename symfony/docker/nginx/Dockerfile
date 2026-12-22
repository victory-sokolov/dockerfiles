FROM nginx:1.30.9-alpine

COPY nginx.conf /etc/nginx/nginx.conf
COPY symfony.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx"]
