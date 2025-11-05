FROM nginx:alpine

# Copy custom nginx config
COPY nginx.conf /etc/nginx/nginx.conf

# Copy custom index page
COPY index.html /usr/share/nginx/html/index.html

# Expose port 8080 (Cloud Run requires non-root port)
EXPOSE 8080

# Run nginx
CMD ["nginx", "-g", "daemon off;"]
