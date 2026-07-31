# Build the Vite bundle, then serve the static output with nginx (~5MB RAM at
# idle) instead of keeping a Node process alive to hand out files that never change.
FROM node:20-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:alpine
# Railway injects PORT; the nginx image runs envsubst over /etc/nginx/templates
# at startup, producing conf.d/default.conf with the real port.
ENV PORT=80
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
