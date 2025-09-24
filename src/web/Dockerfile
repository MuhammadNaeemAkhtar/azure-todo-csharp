FROM node:20-alpine AS build

# make the 'app' folder the current working directory
WORKDIR /app

COPY . .

# install project dependencies
RUN npm ci
# Build the frontend with VITE_API_BASE_URL from environment variable
ARG VITE_API_BASE_URL
# ARG VITE_APPLICATIONINSIGHTS_CONNECTION_STRING


ENV VITE_API_BASE_URL=$VITE_API_BASE_URL
# ENV VITE_APPLICATIONINSIGHTS_CONNECTION_STRING=$VITE_APPLICATIONINSIGHTS_CONNECTION_STRING


RUN npm run build

FROM nginx:alpine

WORKDIR /usr/share/nginx/html
COPY --from=build /app/dist .
COPY --from=build /app/nginx/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["/bin/sh", "-c", "nginx -g \"daemon off;\""]
