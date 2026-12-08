# Stage 1: Build the React TypeScript application with Vite
FROM node:22-alpine AS builder

WORKDIR /app

# Copy manifest files first to leverage Docker layer caching
COPY package.json package-lock.json ./

# Install dependencies deterministically
RUN npm ci

# Copy application source and TypeScript / Vite config
COPY . .

# Run typecheck and build production bundle (output: dist/)
RUN npx tsc --noEmit && npm run build


# Stage 2: Serve static files with Nginx
FROM nginx:1.27-alpine AS runtime

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy built static assets from builder stage
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]