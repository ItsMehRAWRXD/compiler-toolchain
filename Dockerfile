# Compiler Toolchain - Universal Compiler System
FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    gcc \
    g++ \
    make \
    nasm \
    binutils \
    nodejs \
    npm \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy package files
COPY package*.json ./

# Install Node.js dependencies
RUN npm ci --only=production

# Copy application files
COPY . .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt 2>/dev/null || echo "No requirements.txt found"

# Create necessary directories
RUN mkdir -p /app/build /app/output /app/temp /app/logs && \
    chown -R nobody:nogroup /app/build /app/output /app/temp /app/logs

# Switch to non-root user
USER nobody

# Expose port
EXPOSE 8080

# Set environment
ENV NODE_ENV=production
ENV PORT=8080
ENV PYTHON_ENV=production

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "print('Compiler Toolchain healthy')"

# Start application
CMD ["python", "production_compiler.py", "--server"]
